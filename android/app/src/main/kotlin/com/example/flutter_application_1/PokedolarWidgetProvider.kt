package com.example.flutter_application_1

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.BitmapFactory
import android.widget.RemoteViews
import java.io.File

class PokedolarWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId)
        }
    }

    companion object {
        const val PREFS_NAME = "pokedolar_widget_prefs"
        const val KEY_NAME = "pokemon_name"
        const val KEY_NUMBER = "pokemon_number"
        const val KEY_DOLLAR = "dollar_value"
        const val IMAGE_FILE_NAME = "widget_pokemon.png"

        fun updateAllWidgets(context: Context) {
            val appWidgetManager = AppWidgetManager.getInstance(context)
            val componentName = ComponentName(context, PokedolarWidgetProvider::class.java)
            val appWidgetIds = appWidgetManager.getAppWidgetIds(componentName)
            for (appWidgetId in appWidgetIds) {
                updateAppWidget(context, appWidgetManager, appWidgetId)
            }
        }

        private fun updateAppWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val pokemonName = prefs.getString(KEY_NAME, "Abra o app") ?: "Abra o app"
            val pokemonNumber = prefs.getString(KEY_NUMBER, "#0000") ?: "#0000"
            val dollarValue = prefs.getString(KEY_DOLLAR, "R$ --") ?: "R$ --"

            val views = RemoteViews(context.packageName, R.layout.widget_pokedolar)
            views.setTextViewText(R.id.widget_pokemon_name, pokemonName)
            views.setTextViewText(R.id.widget_pokemon_number, pokemonNumber)
            views.setTextViewText(R.id.widget_dollar_value, dollarValue)

            val imageFile = File(context.filesDir, IMAGE_FILE_NAME)
            if (imageFile.exists()) {
                val bitmap = BitmapFactory.decodeFile(imageFile.absolutePath)
                if (bitmap != null) {
                    views.setImageViewBitmap(R.id.widget_pokemon_image, bitmap)
                }
            }

            val launchIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val pendingIntent = PendingIntent.getActivity(
                context,
                0,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
