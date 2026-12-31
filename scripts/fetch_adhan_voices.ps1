<#
.SYNOPSIS
    Checks an adhan recording, converts it to a small MP3 and puts it into the app.

.DESCRIPTION
    Takes a file from this computer or a direct https link, and writes
    android/app/src/main/res/raw/adhan_<voice>.mp3 (or pre_adhan_reminder.mp3) as
    mono, 44100 Hz, 64 kbps. Nothing else has to change: the app finds the voice by
    the name of its file.

    Uses ffmpeg when it is installed, and otherwise the converter that is part of
    Windows 10 and 11.

    A recording is refused when it is not audio, too short or too long, or silent.
    You are warned when it seems to stop in the middle of a phrase. Listen to the
    result once before you publish it: no script can tell who is reciting.

    THIS REPOSITORY IS PUBLIC. Everything in res/raw is given to everybody, so
    -License and -Source are required and are written to assets/AUDIO_SOURCES.md.
    Without permission to share a recording, do not use this script. Copy the file
    to your phone and choose it in the app instead: Adhan > "choose a sheikh's voice
    from your phone". It then stays on your phone.

.EXAMPLE
    .\scripts\fetch_adhan_voices.ps1 -List

.EXAMPLE
    .\scripts\fetch_adhan_voices.ps1 -Voice refaat -File D:\refaat.mp3 `
        -License "Written permission of the family, 2027-01-05" -Source "https://..."

.EXAMPLE
    .\scripts\fetch_adhan_voices.ps1 -Voice makkah -Url "https://upload.wikimedia.org/....webm" `
        -Start 114.2 -End 293.5 -License "CC BY 3.0, 3omar Faruq" -Source "https://commons.wikimedia.org/..."

.NOTES
    If Windows blocks the script, start it like this:
    powershell -ExecutionPolicy Bypass -File scripts\fetch_adhan_voices.ps1 -List
#>
[CmdletBinding(DefaultParameterSetName = 'List')]
param(
    [Parameter(ParameterSetName = 'List')]
    [switch]$List,

    [Parameter(ParameterSetName = 'File', Mandatory = $true)]
    [Parameter(ParameterSetName = 'Url', Mandatory = $true)]
    [ValidateSet('abdelbasset', 'nakshabandi', 'afasy', 'refaat', 'makkah', 'aaqib', 'reminder')]
    [string]$Voice,

    [Parameter(ParameterSetName = 'File', Mandatory = $true)]
    [string]$File,

    [Parameter(ParameterSetName = 'Url', Mandatory = $true)]
    [ValidatePattern('^https://')]
    [string]$Url,

    # What allows you to share it: the name of the licence, or who gave permission.
    [Parameter(ParameterSetName = 'File', Mandatory = $true)]
    [Parameter(ParameterSetName = 'Url', Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$License,

    # The page that shows the licence.
    [Parameter(ParameterSetName = 'File', Mandatory = $true)]
    [Parameter(ParameterSetName = 'Url', Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$Source,

    # Only this part of the recording, in seconds.
    [double]$Start = 0,
    [double]$End = 0,

    # Read by music players, and a place for the name the licence asks for.
    [string]$Title = '',
    [string]$Artist = ''
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$raw = Join-Path $root 'android\app\src\main\res\raw'
$sourcesFile = Join-Path $root 'assets\AUDIO_SOURCES.md'
$bitrate = 64000

# Reads and writes sound. In C#, because PowerShell would need minutes for this.
if (-not ('Islamak.Sound' -as [type])) {
    Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.IO;
using System.Text;

namespace Islamak {
    public class Mp3Info {
        public double Seconds;
        public int SampleRate;
        public int Channels;
        public int Kbps;
        public int Frames;
    }

    public static class Sound {
        static readonly int[] Kbps1 = { 0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320 };
        static readonly int[] Kbps2 = { 0, 8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112, 128, 144, 160 };
        static readonly int[] Rates = { 44100, 48000, 32000 };

        static int AfterTag(byte[] b) {
            if (b.Length < 10 || b[0] != 'I' || b[1] != 'D' || b[2] != '3') return 0;
            return 10 + ((b[6] & 127) << 21 | (b[7] & 127) << 14 | (b[8] & 127) << 7 | (b[9] & 127));
        }

        /// Walks through every frame, so half a file or a renamed one is noticed.
        public static Mp3Info ReadMp3(string path) {
            byte[] b = File.ReadAllBytes(path);
            int i = AfterTag(b), junk = 0;
            long bits = 0, samples = 0;
            Mp3Info info = new Mp3Info();
            while (i + 4 <= b.Length) {
                int version = b[i + 1] >> 3 & 3, layer = b[i + 1] >> 1 & 3, rate = b[i + 2] >> 2 & 3, kbps = b[i + 2] >> 4;
                if (b[i] != 0xFF || (b[i + 1] & 0xE0) != 0xE0 || version == 1 || layer != 1 || rate == 3 || kbps == 0 || kbps == 15) {
                    i++;
                    // A tag at the end is fine, a page of HTML is not.
                    if (info.Frames == 0 && ++junk > 4096) return null;
                    continue;
                }
                bool one = version == 3;
                int sampleRate = Rates[rate] / (one ? 1 : version == 2 ? 2 : 4);
                int k = (one ? Kbps1 : Kbps2)[kbps];
                int size = (one ? 144 : 72) * k * 1000 / sampleRate + (b[i + 2] >> 1 & 1);
                info.Frames++;
                info.SampleRate = sampleRate;
                info.Channels = (b[i + 3] >> 6) == 3 ? 1 : 2;
                bits += k;
                samples += one ? 1152 : 576;
                i += size;
            }
            if (info.Frames < 10) return null;
            info.Kbps = (int)Math.Round((double)bits / info.Frames);
            info.Seconds = (double)samples / info.SampleRate;
            return info;
        }

        /// Mono, 16 bit, as the converters are told to write it.
        public static float[] ReadWav(string path, out int rate) {
            byte[] b = File.ReadAllBytes(path);
            rate = 0;
            int i = 12;
            while (i + 8 <= b.Length && Encoding.ASCII.GetString(b, i, 4) != "data") {
                if (Encoding.ASCII.GetString(b, i, 4) == "fmt ") {
                    rate = BitConverter.ToInt32(b, i + 12);
                    if (BitConverter.ToInt16(b, i + 10) != 1 || BitConverter.ToInt16(b, i + 22) != 16) throw new Exception("not mono, 16 bit");
                }
                int length = BitConverter.ToInt32(b, i + 4);
                i += 8 + length + (length & 1);
            }
            int start = i + 8, n = (b.Length - start) / 2;
            if (n <= 0 || rate == 0) throw new Exception("no sound");
            float[] x = new float[n];
            for (int k = 0; k < n; k++) x[k] = BitConverter.ToInt16(b, start + 2 * k) / 32768f;
            return x;
        }

        public static void WriteWav(string path, float[] x, int rate) {
            using (BinaryWriter w = new BinaryWriter(File.Create(path))) {
                w.Write(Encoding.ASCII.GetBytes("RIFF")); w.Write(36 + 2 * x.Length);
                w.Write(Encoding.ASCII.GetBytes("WAVEfmt ")); w.Write(16); w.Write((short)1); w.Write((short)1);
                w.Write(rate); w.Write(rate * 2); w.Write((short)2); w.Write((short)16);
                w.Write(Encoding.ASCII.GetBytes("data")); w.Write(2 * x.Length);
                foreach (float v in x) w.Write((short)Math.Round(Math.Max(-1f, Math.Min(1f, v)) * 32767f));
            }
        }

        /// Loudness in dB for every twentieth of a second.
        public static double[] Levels(float[] x, int rate) {
            int step = rate / 20;
            double[] levels = new double[x.Length / step];
            for (int i = 0; i < levels.Length; i++) {
                double sum = 0;
                for (int k = i * step; k < (i + 1) * step; k++) sum += x[k] * x[k];
                levels[i] = 10 * Math.Log10(sum / step + 1e-12);
            }
            return levels;
        }

        /// What counts as reciting: near the loudness of the louder quarter.
        public static double Loud(double[] levels) {
            double[] sorted = (double[])levels.Clone();
            Array.Sort(sorted);
            return sorted[sorted.Length * 3 / 4];
        }

        public static float[] Part(float[] x, int rate, double from, double to) {
            int a = Math.Max(0, (int)(from * rate)), b = Math.Min(x.Length, (int)(to * rate));
            float[] part = new float[b - a];
            Array.Copy(x, a, part, 0, part.Length);
            return part;
        }

        /// Only the level changes, by the same amount everywhere, with soft ends.
        public static void Finish(float[] x, int rate, double peakDb, double fadeIn, double fadeOut) {
            float peak = 0;
            foreach (float v in x) peak = Math.Max(peak, Math.Abs(v));
            float gain = (float)(Math.Pow(10, peakDb / 20) / peak);
            int a = (int)(fadeIn * rate), b = (int)(fadeOut * rate);
            for (int i = 0; i < x.Length; i++) {
                float g = gain;
                if (i < a) g *= (float)i / a;
                if (x.Length - i < b) g *= (float)(x.Length - i) / b;
                x[i] *= g;
            }
        }

        static void Frame(List<byte> tag, string id, byte[] body) {
            tag.AddRange(Encoding.ASCII.GetBytes(id));
            tag.AddRange(new byte[] { (byte)(body.Length >> 24), (byte)(body.Length >> 16), (byte)(body.Length >> 8), (byte)body.Length, 0, 0 });
            tag.AddRange(body);
        }

        static byte[] Text(string s) {
            List<byte> body = new List<byte>(new byte[] { 1, 0xFF, 0xFE });
            body.AddRange(Encoding.Unicode.GetBytes(s));
            return body.ToArray();
        }

        /// Keeps the name and the licence inside the file (ID3v2.3).
        public static void Tag(string path, string title, string artist, string license, string source) {
            byte[] b = File.ReadAllBytes(path);
            int start = AfterTag(b);
            List<byte> tag = new List<byte>();
            if (title.Length > 0) Frame(tag, "TIT2", Text(title));
            if (artist.Length > 0) Frame(tag, "TPE1", Text(artist));
            Frame(tag, "TCOP", Text(license));
            Frame(tag, "WOAS", Encoding.ASCII.GetBytes(source));
            int n = tag.Count;
            using (FileStream f = File.Create(path)) {
                byte[] head = { (byte)'I', (byte)'D', (byte)'3', 3, 0, 0, (byte)(n >> 21 & 127), (byte)(n >> 14 & 127), (byte)(n >> 7 & 127), (byte)(n & 127) };
                f.Write(head, 0, 10);
                f.Write(tag.ToArray(), 0, n);
                f.Write(b, start, b.Length - start);
            }
        }
    }
}
'@
}

function Show-Voices {
    foreach ($id in 'abdelbasset', 'nakshabandi', 'afasy', 'refaat', 'makkah', 'aaqib', 'reminder') {
        $path = Get-Target $id
        if (-not (Test-Path $path)) { '{0,-12} missing' -f $id; continue }
        $info = [Islamak.Sound]::ReadMp3($path)
        if ($null -eq $info) { '{0,-12} NOT A VALID MP3' -f $id; continue }
        '{0,-12} {1,6:N1} s  {2,5:N0} KB  {3} kbps  {4} Hz  {5}' -f $id, $info.Seconds,
        ((Get-Item $path).Length / 1KB), $info.Kbps, $info.SampleRate, $(if ($info.Channels -eq 1) { 'mono' } else { 'stereo' })
    }
}

function Get-Target([string]$id) {
    Join-Path $raw $(if ($id -eq 'reminder') { 'pre_adhan_reminder.mp3' } else { "adhan_$id.mp3" })
}

# Windows' own converter. It decides by the ending of $to.
function Convert-WithWindows([string]$from, [string]$to) {
    if ($PSVersionTable.PSEdition -eq 'Core') {
        throw 'Without ffmpeg this needs Windows PowerShell. Start it with: powershell -ExecutionPolicy Bypass -File scripts\fetch_adhan_voices.ps1 ...'
    }
    Add-Type -AssemblyName System.Runtime.WindowsRuntime
    $null = [Windows.Storage.StorageFile, Windows.Storage, ContentType = WindowsRuntime]
    $null = [Windows.Media.Transcoding.MediaTranscoder, Windows.Media.Transcoding, ContentType = WindowsRuntime]
    $null = [Windows.Media.MediaProperties.MediaEncodingProfile, Windows.Media.MediaProperties, ContentType = WindowsRuntime]
    $asTask = [System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 }
    $forResult = @($asTask | Where-Object { $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
    $forProgress = @($asTask | Where-Object { $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncActionWithProgress`1' })[0]
    $wait = { param($operation, $type) $task = $forResult.MakeGenericMethod($type).Invoke($null, @($operation)); $task.Wait(); $task.Result }

    $in = & $wait ([Windows.Storage.StorageFile]::GetFileFromPathAsync($from)) ([Windows.Storage.StorageFile])
    $folder = & $wait ([Windows.Storage.StorageFolder]::GetFolderFromPathAsync((Split-Path $to))) ([Windows.Storage.StorageFolder])
    $out = & $wait ($folder.CreateFileAsync((Split-Path $to -Leaf), [Windows.Storage.CreationCollisionOption]::ReplaceExisting)) ([Windows.Storage.StorageFile])
    $quality = [Windows.Media.MediaProperties.AudioEncodingQuality]::High
    if ($to -like '*.wav') {
        $profile = [Windows.Media.MediaProperties.MediaEncodingProfile]::CreateWav($quality)
        $profile.Audio = [Windows.Media.MediaProperties.AudioEncodingProperties]::CreatePcm(44100, 1, 16)
    }
    else {
        $profile = [Windows.Media.MediaProperties.MediaEncodingProfile]::CreateMp3($quality)
        $profile.Audio = [Windows.Media.MediaProperties.AudioEncodingProperties]::CreateMp3(44100, 1, $bitrate)
    }
    $transcoder = New-Object Windows.Media.Transcoding.MediaTranscoder
    $prepared = & $wait ($transcoder.PrepareFileTranscodeAsync($in, $out, $profile)) ([Windows.Media.Transcoding.PrepareTranscodeResult])
    if (-not $prepared.CanTranscode) { throw "Windows cannot read this file ($($prepared.FailureReason)). Convert it to MP3 first, or install ffmpeg." }
    $forProgress.MakeGenericMethod([double]).Invoke($null, @($prepared.TranscodeAsync())).Wait()
}

function Convert-Sound([string]$from, [string]$to) {
    if (Get-Command ffmpeg -ErrorAction SilentlyContinue) {
        $quality = if ($to -like '*.wav') { @('-c:a', 'pcm_s16le') } else { @('-c:a', 'libmp3lame', '-b:a', "$bitrate") }
        & ffmpeg -hide_banner -loglevel error -y -i $from -vn -map_metadata -1 -ac 1 -ar 44100 @quality $to
        if ($LASTEXITCODE -ne 0) { throw 'ffmpeg cannot read this file.' }
    }
    else { Convert-WithWindows $from $to }
}

if ($PSCmdlet.ParameterSetName -eq 'List') { Show-Voices; return }

$isReminder = $Voice -eq 'reminder'
$shortest, $longest, $smallest = if ($isReminder) { 3, 20, 15KB } else { 40, 260, 100KB }
$target = Get-Target $Voice
$work = Join-Path ([IO.Path]::GetTempPath()) ('islamak-' + [Guid]::NewGuid().ToString('N'))
$null = New-Item -ItemType Directory $work
try {
    if ($Url) {
        $original = Join-Path $work ('original' + [IO.Path]::GetExtension(([Uri]$Url).AbsolutePath))
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        $ProgressPreference = 'SilentlyContinue'
        try { $answer = Invoke-WebRequest $Url -OutFile $original -PassThru -UseBasicParsing -UserAgent 'islamak-voices/1.0' }
        catch { throw "The download failed. $($_.Exception.Message)" }
        $type = [string]$answer.Headers['Content-Type']
        if ($type -notmatch '^(audio/|video/|application/(ogg|octet-stream))') { throw "The link gives '$type', not a recording." }
    }
    else { $original = (Resolve-Path $File).ProviderPath }

    # A page that says "not found" must not become an adhan.
    $bytes = New-Object byte[] 64
    $stream = [IO.File]::OpenRead($original)
    $null = $stream.Read($bytes, 0, 64)
    $stream.Dispose()
    $head = [Text.Encoding]::ASCII.GetString($bytes).TrimStart()
    if ($head -match '^(<|\{|%PDF|PK)') { throw 'This is a web page or a document, not a recording.' }

    $wav = Join-Path $work 'decoded.wav'
    Convert-Sound $original $wav
    $rate = 0
    $sound = [Islamak.Sound]::ReadWav($wav, [ref]$rate)
    $whole = $sound.Length / $rate
    if ($End -le 0 -or $End -gt $whole) { $End = $whole }
    $sound = [Islamak.Sound]::Part($sound, $rate, $Start, $End)

    # Silence at both ends goes, except for a short breath.
    $levels = [Islamak.Sound]::Levels($sound, $rate)
    $loud = [Islamak.Sound]::Loud($levels)
    if ($loud -lt -50) { throw 'The recording is silent.' }
    $first = 0
    while ($levels[$first] -lt $loud - 30) { $first++ }
    $last = $levels.Length - 1
    while ($levels[$last] -lt $loud - 30) { $last-- }
    $sound = [Islamak.Sound]::Part($sound, $rate, $first / 20 - 0.3, ($last + 1) / 20 + 0.6)

    # The last tenth of a second of a complete adhan has already died away.
    $tail = ($levels[($levels.Length - 6)..($levels.Length - 1)] | Measure-Object -Average).Average
    if (-not $isReminder -and $tail -gt $loud - 8) {
        Write-Warning 'The recording is still loud when it ends. It may stop in the middle of the adhan: listen to its end.'
    }

    $seconds = $sound.Length / $rate
    if ($seconds -lt $shortest -or $seconds -gt $longest) {
        throw ('{0:N1} s long. Expected {1} to {2} s. Use -Start and -End to choose a part.' -f $seconds, $shortest, $longest)
    }

    $finished = Join-Path $work 'finished.wav'
    $mp3 = Join-Path $work 'finished.mp3'
    [Islamak.Sound]::Finish($sound, $rate, -1.5, 0.15, $(if ($isReminder) { 0.5 } else { 1.0 }))
    [Islamak.Sound]::WriteWav($finished, $sound, $rate)
    Convert-Sound $finished $mp3
    [Islamak.Sound]::Tag($mp3, $Title, $Artist, $License, $Source)

    $info = [Islamak.Sound]::ReadMp3($mp3)
    $size = (Get-Item $mp3).Length
    if ($null -eq $info -or $size -lt $smallest -or [Math]::Abs($info.Seconds - $seconds) -gt 1) { throw 'The conversion failed.' }
    Move-Item $mp3 $target -Force

    # The table is the end of that file, and has one row for each sound.
    $name = Split-Path $target -Leaf
    $row = '| `{0}` | {1} | {2} | {3:N1} s | {4} Hz, {5} kbps, mono | {6:N0} KB |' -f $name, $Source, $License, $info.Seconds, $info.SampleRate, $info.Kbps, ($size / 1KB)
    $utf8 = New-Object Text.UTF8Encoding $false
    $lines = @([IO.File]::ReadAllText($sourcesFile, $utf8).TrimEnd() -split "`r?`n" | Where-Object { -not $_.StartsWith("| ``$name``") })
    [IO.File]::WriteAllText($sourcesFile, (($lines + $row) -join "`n") + "`n", $utf8)

    "Written: $target"
    $row
    'Listen to it once, then commit it together with assets/AUDIO_SOURCES.md.'
}
finally { Remove-Item $work -Recurse -Force }
