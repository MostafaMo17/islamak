package com.islamak.app.platform

import android.content.Context

/** Compiles whether or not the Android SDK declares the result as nullable. */
internal inline fun <reified T : Any> Context.systemService(): T =
    requireNotNull(getSystemService(T::class.java))
