package com.islamak.app.platform

import android.annotation.SuppressLint
import android.app.Activity
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Build
import android.os.Bundle
import android.os.CancellationSignal
import android.os.Handler
import android.os.Looper
import android.telephony.TelephonyManager
import java.util.Locale

/** One position from the phone itself, without Google Play services. */
class LocationFinder(
    private val activity: Activity,
    private val permissions: PermissionHelper,
) {
    /** Error codes are the ones `NativeChannel` knows in Dart. */
    interface Callback {
        fun onFound(location: Map<String, Any?>)
        fun onError(code: String)
    }

    private val manager = activity.systemService<LocationManager>()
    private val handler = Handler(Looper.getMainLooper())

    fun find(callback: Callback) {
        permissions.askLocation { isGranted ->
            when {
                !isGranted -> callback.onError("PERMISSION_DENIED")
                !isLocationOn() -> callback.onError("LOCATION_DISABLED")
                else -> tryProviders(usableProviders(), callback)
            }
        }
    }

    private fun isLocationOn(): Boolean =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            manager.isLocationEnabled
        } else {
            manager.isProviderEnabled(LocationManager.NETWORK_PROVIDER) ||
                manager.isProviderEnabled(LocationManager.GPS_PROVIDER)
        }

    /** The network answers in a second, also indoors. GPS is the fallback. */
    private fun usableProviders(): List<String> {
        val providers = mutableListOf(LocationManager.NETWORK_PROVIDER)
        // Before Android 12, GPS needs the precise permission.
        if (permissions.hasFineLocation() || Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            providers.add(LocationManager.GPS_PROVIDER)
        }
        return providers.filter { it in manager.allProviders && manager.isProviderEnabled(it) }
    }

    private fun tryProviders(providers: List<String>, callback: Callback) {
        val provider = providers.firstOrNull()
        if (provider == null) {
            val last = lastKnown()
            if (last != null) callback.onFound(describe(last)) else callback.onError("LOCATION_UNAVAILABLE")
            return
        }
        request(provider) { location ->
            if (location != null) {
                callback.onFound(describe(location))
            } else {
                tryProviders(providers.drop(1), callback)
            }
        }
    }

    /** Calls [onResult] exactly once, with `null` after the time limit. */
    @SuppressLint("MissingPermission")
    private fun request(provider: String, onResult: (Location?) -> Unit) {
        val limit = if (provider == LocationManager.GPS_PROVIDER) GPS_MILLIS else NETWORK_MILLIS
        var isDone = false
        fun finish(location: Location?) {
            if (isDone) return
            isDone = true
            onResult(location)
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val signal = CancellationSignal()
            handler.postDelayed(
                {
                    signal.cancel()
                    finish(null)
                },
                limit,
            )
            manager.getCurrentLocation(provider, signal, activity.mainExecutor) { finish(it) }
        } else {
            val listener = object : LocationListener {
                override fun onLocationChanged(location: Location) = finish(location)

                // Older Android calls these, and has no default for them.
                @Deprecated("Deprecated in Java")
                override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) = Unit
                override fun onProviderEnabled(provider: String) = Unit
                override fun onProviderDisabled(provider: String) = Unit
            }
            handler.postDelayed(
                {
                    manager.removeUpdates(listener)
                    finish(null)
                },
                limit,
            )
            @Suppress("DEPRECATION")
            manager.requestSingleUpdate(provider, listener, Looper.getMainLooper())
        }
    }

    @SuppressLint("MissingPermission")
    private fun lastKnown(): Location? = manager.allProviders
        .mapNotNull { provider ->
            try {
                manager.getLastKnownLocation(provider)
            } catch (error: SecurityException) {
                null
            }
        }
        .maxByOrNull { it.time }

    private fun describe(location: Location): Map<String, Any?> = mapOf(
        "latitude" to location.latitude,
        "longitude" to location.longitude,
        "accuracy" to location.accuracy.toDouble(),
        "countryCode" to countryCode(),
    )

    /** From the mobile network. `null` without a SIM card. */
    private fun countryCode(): String? =
        activity.getSystemService(TelephonyManager::class.java)
            ?.networkCountryIso
            ?.uppercase(Locale.ROOT)
            ?.takeIf { it.length == 2 }

    private companion object {
        const val NETWORK_MILLIS = 8_000L
        const val GPS_MILLIS = 20_000L
    }
}
