package com.example.pokedolar

import android.content.Context
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val channelName = "com.example.pokedolar/widget"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        PokedolarWidgetWorker.schedulePeriodicWork(applicationContext)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                if (call.method == "updateWidget") {
                    val pokemonName = call.argument<String>("pokemonName") ?: "???"
                    val pokemonNumber = call.argument<String>("pokemonNumber") ?: "#0000"
                    val dollarValue = call.argument<String>("dollarValue") ?: "R$ --"
                    val imageBytes = call.argument<ByteArray>("imageBytes")

                    val prefs = applicationContext.getSharedPreferences(
                        PokedolarWidgetProvider.PREFS_NAME,
                        Context.MODE_PRIVATE
                    )
                    prefs.edit()
                        .putString(PokedolarWidgetProvider.KEY_NAME, pokemonName)
                        .putString(PokedolarWidgetProvider.KEY_NUMBER, pokemonNumber)
                        .putString(PokedolarWidgetProvider.KEY_DOLLAR, dollarValue)
                        .apply()

                    if (imageBytes != null && imageBytes.isNotEmpty()) {
                        val imageFile = File(
                            applicationContext.filesDir,
                            PokedolarWidgetProvider.IMAGE_FILE_NAME
                        )
                        imageFile.writeBytes(imageBytes)
                    }

                    PokedolarWidgetProvider.updateAllWidgets(applicationContext)
                    result.success(true)
                } else {
                    result.notImplemented()
                }
            }
    }
}
