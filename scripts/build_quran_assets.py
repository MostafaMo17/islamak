"""Builds the Quran, tafsir, fonts and adhan of the app from their sources.

    python scripts/build_quran_assets.py [download folder]

Nothing here is typed by hand. The archives of the King Fahd Complex are checked
against the SHA-256 it publishes, every ayah is compared with the independent text
of Tanzil, and nothing is written unless every check passes. Needs only Python 3.
"""

import hashlib
import io
import json
import re
import sys
import tempfile
import unicodedata
import urllib.request
import xml.etree.ElementTree as ElementTree
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
KFGQPC = 'https://qurancomplex.gov.sa/files/'
PLEX = 'https://raw.githubusercontent.com/google/fonts/main/ofl/ibmplexsansarabic/'

# Published on https://qurancomplex.gov.sa/quran-developer-platform
HAFS = ('quran-data-hafs-3.0.zip',
        '6d4b6b2b6a290bda1d8e3179bc6aab7d49f6faedd3f2d31f7d589d5e6e99f8f4')
TAFSIR = ('simplified-tafsir-data-3.0.zip',
          '443a6927dbbf9df0fb63792dc83b83511f7d308f3ec322c9230fbebfe3c69c86')
TANZIL_META = 'https://tanzil.net/res/text/metadata/quran-data.xml'
TANZIL_TEXT = ('https://tanzil.net/pub/download/index.php?quranType=uthmani'
               '&outType=txt-2&agree=true')
# By Aaqib Azeez, CC0: commons.wikimedia.org, `The Adhan - Muslim Call to Prayer`.
ADHAN = ('https://upload.wikimedia.org/wikipedia/commons/7/7d/'
         'The_Adhan_-_Muslim_Call_to_Prayer_-_Aaqib_Azeez.mp3',
         '0faa59e2028bbb2f60a670b53ec89ffcf628f3c195b43fb41d9bdbc99000c1b3')
WEIGHTS = ('Regular', 'Medium', 'SemiBold', 'Bold')


def check(is_valid, problem):
    if not is_valid:
        sys.exit(f'STOPPED, nothing written: {problem}')


def fetch(folder, name, url, sha256=None):
    path = folder / name
    if not path.exists():
        print('downloading', url)
        request = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'})
        with urllib.request.urlopen(request, timeout=300) as response:
            path.write_bytes(response.read())
    data = path.read_bytes()
    if sha256:
        check(hashlib.sha256(data).hexdigest() == sha256, f'{name} is not the official file')
    return data


def read_member(archive, suffix):
    with zipfile.ZipFile(io.BytesIO(archive)) as file:
        names = [name for name in file.namelist() if name.endswith(suffix)]
        check(len(names) == 1, f'{suffix} not found')
        return file.read(names[0])


def search_text(text):
    """The modern spelling, with the vocative as people type it. The source joins
    it: `ياأيها`, `ياموسى`. Only used for search, never shown."""
    text = ' '.join(text.replace('\u200e', '').replace('\u0640', '').split())
    return re.sub('(?<!\\S)(و?يا|ها(?=أنتم))(?!بس|سين)(?=[\u0621-\u064a])', '\\1 ', text)


def skeleton(text):
    """The bare letters, which two correct texts must share. The sources encode
    small alefs, hamzas and maddas differently."""
    text = unicodedata.normalize('NFD', text)
    text = ''.join(c for c in text if not unicodedata.combining(c))
    text = re.sub('[\u0640\u0621\u06d6-\u06ed\u08d3-\u08ff\\s]', '', text)
    return text.translate(str.maketrans('ٱىیئؤ', 'ايييو'))


def printed_words(hafs):
    """Every word of the official Word document, with whether it starts a line."""
    document = zipfile.ZipFile(io.BytesIO(read_member(hafs, '_v30.docx')))
    word_ns = '{http://schemas.openxmlformats.org/wordprocessingml/2006/main}'
    body = ElementTree.fromstring(document.read('word/document.xml'))[0]

    def text_of(node):
        if node.tag == word_ns + 'br':
            return '\n'
        own = node.text or '' if node.tag == word_ns + 't' else ''
        return own + ''.join(text_of(child) for child in node)

    words, titles = [], 0
    for paragraph in body.findall(word_ns + 'p'):
        text = text_of(paragraph)
        if text.split()[:1] == ['سُورَةُ']:
            titles += 1
            continue
        for line in text.split('\n'):
            words += [(word, index == 0) for index, word in enumerate(line.split())]
    check(titles == 114, f'{titles} titles in the document')
    return words


def add_line_breaks(rows, words, ayahs):
    """Puts a newline in front of every word that starts a printed line, and
    checks each ayah against the line numbers of the database."""
    position, page, line = 0, 0, 0
    basmala = ayahs[0]['textUthmani'].split()
    for row, ayah in zip(rows, ayahs):
        key = ayah['surahId'], ayah['ayahNumber']
        own = ayah['textUthmani'].split()
        if key[1] == 1 and key[0] not in (1, 9):
            printed = ''.join(word for word, _ in words[position:position + 4])
            check(skeleton(printed) == skeleton(''.join(basmala)), f'printed basmala at {key}')
            position += 4
        printed = words[position:position + len(own) + 1]
        position += len(own) + 1
        check([w for w, _ in printed[:-1]] == own, f'printed words at {key}: {printed[:4]} {own[:4]}')
        check(printed[-1][0].startswith('\u06dd') and not printed[-1][1], f'printed mark at {key}')
        starts = [is_start for _, is_start in printed[:-1]]
        check(sum(starts[1:]) == row['line_end'] - row['line_start'], f'printed lines at {key}')
        is_new = page != row['page'] or line != row['line_start']
        check(starts[0] == is_new, f'line of {key}')
        page, line = row['page'], row['line_end']
        text = ''.join(('\n' if start else ' ') + word for word, start in zip(own, starts))
        check(text.split() == own, f'words of {key}')
        ayah['textUthmani'] = text[1:] if text[0] == ' ' else text
    check(position == len(words), 'words left over in the document')


def build_quran(hafs, meta, tanzil_text):
    rows = json.loads(read_member(hafs, '_v30.json').decode('utf-8-sig'))
    root = ElementTree.fromstring(meta)
    suras = {int(s.get('index')): s for s in root.find('suras')}
    quarters = [(int(e.get('sura')), int(e.get('aya'))) for e in root.find('hizbs')]
    check(len(quarters) == 240, 'quarters')

    tanzil = {}
    for line in tanzil_text.decode('utf-8-sig').splitlines():
        parts = line.split('|')
        if len(parts) == 3:
            tanzil[int(parts[0]), int(parts[1])] = parts[2]
    check(len(tanzil) == 6236, 'Tanzil text')
    basmala = tanzil[1, 1]

    surahs, ayahs, quarter = [], [], 0
    marks, lines, different = set(), {}, []
    for row in rows:
        key = surah, number = row['sura_no'], row['aya_no']
        match = re.fullmatch('(.+?)\\s*\u06dd([\u0660-\u0669]+)', row['aya_text_unicode'].strip(), re.S)
        check(match and int(match[2]) == number, f'ayah mark at {key}')
        text = match[1].strip()
        check(text and not re.search('[<>&A-Za-z]', text), f'text at {key}')
        if number == 1:
            info = suras[surah]
            surahs.append({
                'id': surah,
                'nameAr': row['sura_name_ar'].strip(),
                'nameEn': row['sura_name_en'].strip(),
                'revelationType': info.get('type').lower(),
                'ayahCount': int(info.get('ayas')),
                'startPage': row['page'],
            })
        while quarter < 240 and quarters[quarter] <= key:
            quarter += 1
        ayahs.append({
            'surahId': surah, 'ayahNumber': number, 'pageNumber': row['page'],
            # Not from the column `jozz`: in five places it contradicts the marks
            # printed in the text itself, which agree with Tanzil.
            'juzNumber': (quarter - 1) // 8 + 1, 'hizbNumber': (quarter - 1) // 4 + 1,
            'textUthmani': text,
            'textImlaei': search_text(row['aya_text_emlaey']),
        })
        if text.startswith('\u06de'):
            marks.add(key)
        lines[row['page']] = max(lines.get(row['page'], 0), row['line_end'])
        other = tanzil[key]
        if number == 1 and surah not in (1, 9):
            # Tanzil puts the basmala in front of the first ayah.
            words = other.split(' ')
            check(skeleton(''.join(words[:4])) == skeleton(basmala), f'Tanzil basmala at {surah}')
            other = ' '.join(words[4:])
        if skeleton(text) != skeleton(other):
            different.append((key, skeleton(text), skeleton(other)))

    # Counts, order and boundaries, each against the second source.
    check([s['id'] for s in surahs] == list(range(1, 115)), '114 surahs')
    check(len(ayahs) == 6236, '6236 ayahs')
    expected = [(s['id'], n) for s in surahs for n in range(1, s['ayahCount'] + 1)]
    check([(a['surahId'], a['ayahNumber']) for a in ayahs] == expected, 'order of ayahs')
    for field, count in (('pageNumber', 604), ('juzNumber', 30), ('hizbNumber', 60)):
        previous = 0
        for ayah in ayahs:
            check(ayah[field] in (previous, previous + 1), f'gap in {field} at {ayah[field]}')
            previous = ayah[field]
        check(previous == count, f'{count} for {field}')
    # The pages are those of the edition the Complex publishes now. About 25 of
    # them start an ayah or a few away from the older edition Tanzil follows.
    check(all(end == (8 if page <= 2 else 15) for page, end in lines.items()), '15 lines a page')
    unmarked = [k for k in quarters[::4] if k not in marks and k[1] != 1]
    check(not unmarked, f'hizbs without a mark in the official text: {unmarked}')
    opening = skeleton(ayahs[0]['textUthmani'])
    check(not any(skeleton(a['textUthmani']).startswith(opening)
                  for a in ayahs[1:] if a['ayahNumber'] == 1), 'basmala inside a first ayah')
    add_line_breaks(rows, printed_words(hafs), ayahs)
    print('letters that differ from Tanzil:', len(different))
    for item in different[:20]:
        print('  ', *item)
    check(not different, 'the two texts disagree')
    return {'source': 'King Fahd Glorious Quran Printing Complex, Hafs 3.0', 'surahs': surahs, 'ayahs': ayahs}


def build_tafsir(archive):
    import csv
    text = read_member(archive, 'tafseerMouaser_v03.csv').decode('utf-8-sig')
    entries = []
    for row in csv.DictReader(io.StringIO(text)):
        key = row['sura_no'], row['aya_no']
        content = row['aya_tafseer']
        # The number of the ayah in front. Two brackets are missing in the source.
        content, count = re.subn(r'^\s*\[?[\d،\s]+\]\s*', '', content)
        check(count == 1, f'number at {key}')
        # Quran words are marked with a tag and private brackets of the font.
        content = re.sub(r"<span class='aya'>\ufd61\s*(.+?)\s*\ufd60</span>", '\ufd3f\\1\ufd3e', content)
        content = content.replace('\u200a', '').replace('\u202f', '').replace('\ufe91', 'ب').replace('\ufedf', 'ل')
        # Paragraph breaks that the source lost: a full stop glued to a word.
        content = re.sub('\\.(?=[\u0621-\u064a\ufd3f])', '. ', content)
        content = ' '.join(content.split())
        check(content and not re.search('[<>&A-Za-z\ufd60\ufd61]', content), f'tafsir at {key}: {content[:80]}')
        entries.append({'surahId': int(key[0]), 'ayahNumber': int(key[1]), 'textContent': content})
    return {'sourceId': 'muyassar', 'source': 'King Fahd Glorious Quran Printing Complex, Tafsir Muyassar 3.0', 'entries': entries}


def main():
    folder = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(tempfile.gettempdir()) / 'islamak-sources'
    folder.mkdir(parents=True, exist_ok=True)
    hafs = fetch(folder, HAFS[0], KFGQPC + HAFS[0], HAFS[1])
    tafsir_zip = fetch(folder, TAFSIR[0], KFGQPC + TAFSIR[0], TAFSIR[1])
    quran = build_quran(hafs, fetch(folder, 'quran-data.xml', TANZIL_META),
                        fetch(folder, 'tanzil-uthmani.txt', TANZIL_TEXT))
    tafsir = build_tafsir(tafsir_zip)
    keys = [(a['surahId'], a['ayahNumber']) for a in quran['ayahs']]
    check([(e['surahId'], e['ayahNumber']) for e in tafsir['entries']] == keys, 'tafsir for every ayah')

    files = {
        'assets/data/quran.json': json.dumps(quran, ensure_ascii=False, separators=(',', ':')).encode(),
        'assets/data/tafsir_muyassar.json': json.dumps(tafsir, ensure_ascii=False, separators=(',', ':')).encode(),
        # Unmodified, as its licence asks. Only the file name is ours.
        'assets/fonts/UthmanicHafs.ttf': read_member(hafs, 'kfgqpc_hafs_v30.ttf'),
        'android/app/src/main/res/raw/adhan_aaqib.mp3': fetch(folder, 'adhan.mp3', *ADHAN),
        'assets/fonts/IBMPlexSansArabic-OFL.txt': fetch(folder, 'OFL.txt', PLEX + 'OFL.txt'),
    }
    for weight in WEIGHTS:
        name = f'IBMPlexSansArabic-{weight}.ttf'
        files[f'assets/fonts/{name}'] = fetch(folder, name, PLEX + name)
    for name, data in files.items():
        if name.endswith('.ttf'):
            check(data[:4] == b'\x00\x01\x00\x00' and len(data) > 50_000, f'{name} is not a font')
    for name, data in files.items():
        (ROOT / name).parent.mkdir(parents=True, exist_ok=True)
        (ROOT / name).write_bytes(data)
        print(f'{len(data) / 1024:8.0f} KB  {name}')
    print('114 surahs, 6236 ayahs, 604 pages, 30 juz, 60 hizbs, 6236 tafsir entries: all checked')


if __name__ == '__main__':
    main()
