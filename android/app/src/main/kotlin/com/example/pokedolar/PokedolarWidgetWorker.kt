package com.example.pokedolar

import android.content.Context
import androidx.work.Constraints
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.ExistingWorkPolicy
import androidx.work.NetworkType
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.Worker
import androidx.work.WorkerParameters
import org.json.JSONObject
import java.io.File
import java.net.HttpURLConnection
import java.net.URL
import java.util.Locale
import java.util.concurrent.TimeUnit
import kotlin.math.roundToInt

class PokedolarWidgetWorker(
    appContext: Context,
    workerParams: WorkerParameters
) : Worker(appContext, workerParams) {

    override fun doWork(): Result {
        return try {
            val rate = fetchDollarRate()
            val pokemonNumber = (rate * 100).roundToInt().coerceIn(1, 1025)

            val pokemonJson = fetchText("https://pokeapi.co/api/v2/pokemon/$pokemonNumber")
            val pokemonObj = JSONObject(pokemonJson)
            val rawName = pokemonObj.getString("name")
            val pokemonName = rawName.replaceFirstChar {
                if (it.isLowerCase()) it.titlecase(Locale.getDefault()) else it.toString()
            }

            val sprites = pokemonObj.getJSONObject("sprites")
            val officialArtwork = sprites.optJSONObject("other")?.optJSONObject("official-artwork")
            val imageUrl = officialArtwork?.optString("front_default")
                ?.takeIf { it.isNotBlank() && it != "null" }
                ?: sprites.optString("front_default", "")

            if (imageUrl.isNotBlank() && imageUrl != "null") {
                val imageBytes = fetchBytes(imageUrl)
                val imageFile = File(applicationContext.filesDir, PokedolarWidgetProvider.IMAGE_FILE_NAME)
                imageFile.writeBytes(imageBytes)
            }

            val formattedNumber = String.format(Locale.US, "Nº %04d", pokemonNumber)
            val formattedRate = String.format(Locale.US, "R$ %.2f", rate)

            val prefs = applicationContext.getSharedPreferences(
                PokedolarWidgetProvider.PREFS_NAME,
                Context.MODE_PRIVATE
            )
            prefs.edit()
                .putString(PokedolarWidgetProvider.KEY_NAME, pokemonName)
                .putString(PokedolarWidgetProvider.KEY_NUMBER, formattedNumber)
                .putString(PokedolarWidgetProvider.KEY_DOLLAR, formattedRate)
                .apply()

            PokedolarWidgetProvider.updateAllWidgets(applicationContext)
            Result.success()
        } catch (e: Exception) {
            Result.retry()
        }
    }

    private fun fetchDollarRate(): Double {
        return try {
            val awesomeJson = fetchText("https://economia.awesomeapi.com.br/json/last/USD-BRL")
            JSONObject(awesomeJson).getJSONObject("USDBRL").getString("bid").toDouble()
        } catch (_: Exception) {
            val fallbackJson = fetchText("https://api.exchangerate-api.com/v4/latest/USD")
            JSONObject(fallbackJson).getJSONObject("rates").getDouble("BRL")
        }
    }

    private fun fetchText(urlString: String): String {
        val connection = (URL(urlString).openConnection() as HttpURLConnection).apply {
            connectTimeout = 10_000
            readTimeout = 10_000
            requestMethod = "GET"
        }
        return connection.inputStream.bufferedReader().use { it.readText() }
    }

    private fun fetchBytes(urlString: String): ByteArray {
        val connection = (URL(urlString).openConnection() as HttpURLConnection).apply {
            connectTimeout = 10_000
            readTimeout = 10_000
            requestMethod = "GET"
        }
        return connection.inputStream.use { it.readBytes() }
    }

    companion object {
        private const val WORK_NAME = "pokedolar_widget_periodic_update"
        private const val IMMEDIATE_WORK_NAME = "pokedolar_widget_immediate_update"

        fun schedulePeriodicWork(context: Context) {
            val constraints = Constraints.Builder()
                .setRequiredNetworkType(NetworkType.CONNECTED)
                .build()

            val request = PeriodicWorkRequestBuilder<PokedolarWidgetWorker>(30, TimeUnit.MINUTES)
                .setConstraints(constraints)
                .build()

            WorkManager.getInstance(context).enqueueUniquePeriodicWork(
                WORK_NAME,
                ExistingPeriodicWorkPolicy.KEEP,
                request
            )
        }

        fun triggerImmediateUpdate(context: Context) {
            val constraints = Constraints.Builder()
                .setRequiredNetworkType(NetworkType.CONNECTED)
                .build()

            val request = OneTimeWorkRequestBuilder<PokedolarWidgetWorker>()
                .setConstraints(constraints)
                .build()

            WorkManager.getInstance(context).enqueueUniqueWork(
                IMMEDIATE_WORK_NAME,
                ExistingWorkPolicy.REPLACE,
                request
            )
        }

        fun cancelPeriodicWork(context: Context) {
            WorkManager.getInstance(context).cancelUniqueWork(WORK_NAME)
        }
    }
}
