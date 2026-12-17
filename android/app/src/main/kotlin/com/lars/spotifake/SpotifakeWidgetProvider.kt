package com.lars.spotifake

import android.appwidget.AppWidgetManager
import android.content.Context
import android.graphics.BitmapFactory
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Homescreen-Widget (Abschnitt A7): kleiner Player mit aktuellem Song
 * (Titel, Interpret, Cover) und den Tasten previous / play-pause / next.
 *
 * Die Inhalte kommen aus den SharedPreferences, die der Dart-seitige
 * WidgetService ueber das home_widget-Plugin schreibt. Klicks oeffnen die
 * MainActivity mit einem spotifake://widget/...-URI, das Flutter aufnimmt.
 */
class SpotifakeWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: android.content.SharedPreferences
    ) {
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.spotifake_widget)

            val title = widgetData.getString("title", null) ?: "Spotifake"
            val artist = widgetData.getString("artist", null) ?: ""
            val playing = widgetData.getBoolean("playing", false)
            val artworkPath = widgetData.getString("artworkPath", null)

            views.setTextViewText(R.id.widget_title, title)
            views.setTextViewText(R.id.widget_artist, artist)
            views.setImageViewResource(
                R.id.widget_playpause,
                if (playing) android.R.drawable.ic_media_pause else android.R.drawable.ic_media_play
            )

            if (!artworkPath.isNullOrEmpty()) {
                val bitmap = BitmapFactory.decodeFile(artworkPath)
                if (bitmap != null) {
                    views.setImageViewBitmap(R.id.widget_artwork, bitmap)
                } else {
                    views.setImageViewResource(
                        R.id.widget_artwork,
                        context.applicationInfo.icon
                    )
                }
            } else {
                views.setImageViewResource(R.id.widget_artwork, context.applicationInfo.icon)
            }

            // Root-Klick oeffnet die App, Steuer-Tasten senden widget-spezifische URIs.
            views.setOnClickPendingIntent(
                R.id.widget_root,
                HomeWidgetLaunchIntent.getActivity(
                    context, MainActivity::class.java, Uri.parse("spotifake://widget/open")
                )
            )
            views.setOnClickPendingIntent(
                R.id.widget_artwork,
                HomeWidgetLaunchIntent.getActivity(
                    context, MainActivity::class.java, Uri.parse("spotifake://widget/open")
                )
            )
            views.setOnClickPendingIntent(
                R.id.widget_prev,
                HomeWidgetLaunchIntent.getActivity(
                    context, MainActivity::class.java, Uri.parse("spotifake://widget/previous")
                )
            )
            views.setOnClickPendingIntent(
                R.id.widget_playpause,
                HomeWidgetLaunchIntent.getActivity(
                    context, MainActivity::class.java, Uri.parse("spotifake://widget/playpause")
                )
            )
            views.setOnClickPendingIntent(
                R.id.widget_next,
                HomeWidgetLaunchIntent.getActivity(
                    context, MainActivity::class.java, Uri.parse("spotifake://widget/next")
                )
            )

            appWidgetManager.updateAppWidget(id, views)
        }
    }
}