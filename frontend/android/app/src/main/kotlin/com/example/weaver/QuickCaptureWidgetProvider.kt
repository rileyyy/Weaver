package com.example.weaver

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

/**
 * The "+ Add to Weaver" home-screen widget: one button that opens the app
 * straight into quick capture. It shows no items, so it needs no sign-in,
 * network or background refresh of its own.
 */
class QuickCaptureWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        val views = RemoteViews(context.packageName, R.layout.quick_capture_widget).apply {
            setOnClickPendingIntent(R.id.quick_capture_widget_root, captureIntent(context))
        }
        appWidgetIds.forEach { appWidgetManager.updateAppWidget(it, views) }
    }

    private fun captureIntent(context: Context): PendingIntent {
        // SINGLE_TOP delivers to a running Weaver through onNewIntent rather
        // than stacking a second copy of the app on top of it.
        val intent = Intent(context, MainActivity::class.java)
            .setAction(MainActivity.ACTION_QUICK_CAPTURE)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        return PendingIntent.getActivity(
            context,
            0,
            intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
    }
}
