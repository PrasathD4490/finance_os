package com.prasath.finance_os

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class FinanceOsWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.financeos_widget).apply {
                setTextViewText(
                    R.id.widget_title,
                    widgetData.getString("title", "FinanceOS") ?: "FinanceOS",
                )
                setTextViewText(
                    R.id.widget_bank,
                    widgetData.getString("bank", "Banks ₹0") ?: "Banks ₹0",
                )
                setTextViewText(
                    R.id.widget_next_emi,
                    widgetData.getString("next_emi", "No active EMI")
                        ?: "No active EMI",
                )
                setTextViewText(
                    R.id.widget_due,
                    widgetData.getString("due", "Open app to refresh")
                        ?: "Open app to refresh",
                )
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
