package com.islamak.app.compass

import android.app.Activity
import android.hardware.GeomagneticField
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.view.Surface
import com.islamak.app.platform.systemService
import io.flutter.plugin.common.EventChannel

/**
 * Streams where the top of the screen points, in degrees from true north, with
 * the accuracy of the sensor from 0 to 3. Dart smooths the values.
 *
 * The sensors only run while the qibla screen listens and the app is in front.
 */
class CompassStreamHandler(private val activity: Activity) :
    EventChannel.StreamHandler,
    SensorEventListener {
    private val sensors = activity.systemService<SensorManager>()
    private val magnetometer: Sensor? = sensors.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD)
    private val rotationVector: Sensor? = sensors.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR)
    private val accelerometer: Sensor? = sensors.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)

    private val deviceMatrix = FloatArray(9)
    private val screenMatrix = FloatArray(9)
    private val orientation = FloatArray(3)
    private var gravity: FloatArray? = null
    private var field: FloatArray? = null

    private var sink: EventChannel.EventSink? = null
    private var declination = 0f
    private var accuracy = SensorManager.SENSOR_STATUS_ACCURACY_HIGH

    /** Without a magnetometer no sensor knows where north is. */
    val isAvailable: Boolean
        get() = magnetometer != null && (rotationVector != null || accelerometer != null)

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        val place = arguments as? Map<*, *>
        val latitude = (place?.get("latitude") as? Number)?.toFloat()
        val longitude = (place?.get("longitude") as? Number)?.toFloat()
        // Sensors measure from magnetic north, the qibla from true north.
        declination = if (latitude == null || longitude == null) {
            0f
        } else {
            GeomagneticField(latitude, longitude, 0f, System.currentTimeMillis()).declination
        }
        sink = events
        start()
    }

    override fun onCancel(arguments: Any?) {
        stop()
        sink = null
    }

    /** Continues after [pause], if somebody still listens. */
    fun resume() {
        if (sink != null) start()
    }

    fun pause() = stop()

    private fun start() {
        stop()
        if (!isAvailable) return
        if (rotationVector != null) {
            sensors.registerListener(this, rotationVector, SensorManager.SENSOR_DELAY_UI)
            // Only for its accuracy, which the combined sensor rarely reports.
            sensors.registerListener(this, magnetometer, SensorManager.SENSOR_DELAY_NORMAL)
        } else {
            sensors.registerListener(this, accelerometer, SensorManager.SENSOR_DELAY_UI)
            sensors.registerListener(this, magnetometer, SensorManager.SENSOR_DELAY_UI)
        }
    }

    private fun stop() {
        sensors.unregisterListener(this)
        gravity = null
        field = null
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {
        if (sensor?.type == Sensor.TYPE_MAGNETIC_FIELD) {
            this.accuracy = accuracy.coerceIn(0, 3)
        }
    }

    override fun onSensorChanged(event: SensorEvent?) {
        if (event == null) return
        when (event.sensor.type) {
            Sensor.TYPE_ROTATION_VECTOR -> {
                // Some phones send five values, which older Android rejects.
                val vector = if (event.values.size > 4) event.values.copyOf(4) else event.values
                SensorManager.getRotationMatrixFromVector(deviceMatrix, vector)
                send()
            }
            Sensor.TYPE_ACCELEROMETER -> gravity = lowPass(gravity, event.values)
            Sensor.TYPE_MAGNETIC_FIELD -> if (rotationVector == null) {
                val newField = lowPass(field, event.values)
                field = newField
                val down = gravity ?: return
                if (SensorManager.getRotationMatrix(deviceMatrix, null, down, newField)) send()
            }
        }
    }

    /** The two raw sensors tremble much more than the combined one. */
    private fun lowPass(previous: FloatArray?, values: FloatArray): FloatArray {
        if (previous == null) return values.copyOf(3)
        for (index in 0 until 3) {
            previous[index] += RAW_WEIGHT * (values[index] - previous[index])
        }
        return previous
    }

    private fun send() {
        @Suppress("DEPRECATION")
        val rotation = activity.windowManager.defaultDisplay.rotation
        val axisX: Int
        val axisY: Int
        when (rotation) {
            Surface.ROTATION_90 -> {
                axisX = SensorManager.AXIS_Y
                axisY = SensorManager.AXIS_MINUS_X
            }
            Surface.ROTATION_180 -> {
                axisX = SensorManager.AXIS_MINUS_X
                axisY = SensorManager.AXIS_MINUS_Y
            }
            Surface.ROTATION_270 -> {
                axisX = SensorManager.AXIS_MINUS_Y
                axisY = SensorManager.AXIS_X
            }
            else -> {
                axisX = SensorManager.AXIS_X
                axisY = SensorManager.AXIS_Y
            }
        }
        SensorManager.remapCoordinateSystem(deviceMatrix, axisX, axisY, screenMatrix)
        SensorManager.getOrientation(screenMatrix, orientation)
        val degrees = Math.toDegrees(orientation[0].toDouble()) + declination
        val heading = (degrees % 360.0 + 360.0) % 360.0
        sink?.success(mapOf("heading" to heading, "accuracy" to accuracy))
    }

    private companion object {
        const val RAW_WEIGHT = 0.2f
    }
}
