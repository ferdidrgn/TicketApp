package com.ferdidrgn.ticketapp

import android.os.Bundle
import android.content.ComponentName
import android.content.pm.PackageManager
import androidx.core.view.WindowCompat
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val iconChannel = "com.tiyatrol.app/icon"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, iconChannel)
            .setMethodCallHandler { call, result ->
                val classic = ComponentName(this, "$packageName.MainActivityClassic")
                val ribbon = ComponentName(this, "$packageName.MainActivityRibbon")
                when (call.method) {
                    "getIcon" -> {
                        val state = packageManager.getComponentEnabledSetting(ribbon)
                        result.success(if (state == PackageManager.COMPONENT_ENABLED_STATE_ENABLED) "ribbon" else "classic")
                    }
                    "setIcon" -> {
                        val requested = call.argument<String>("icon")
                        if (requested != "classic" && requested != "ribbon") {
                            result.error("invalid_icon", "Unknown app icon", null)
                        } else {
                            val selected = if (requested == "ribbon") ribbon else classic
                            val other = if (requested == "ribbon") classic else ribbon
                            packageManager.setComponentEnabledSetting(
                                selected,
                                PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
                                PackageManager.DONT_KILL_APP,
                            )
                            packageManager.setComponentEnabledSetting(
                                other,
                                PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                                PackageManager.DONT_KILL_APP,
                            )
                            result.success(null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        // Native katmanda tam ekran geçiş pencerelerini temizle
        WindowCompat.setDecorFitsSystemWindows(window, false)

        super.onCreate(savedInstanceState)

        // NOT: window.isStatusBarContrastEnforced / isNavigationBarContrastEnforced
        // (ve styles.xml'deki android:statusBarColor/navigationBarColor) Android 15
        // (API 35) itibarıyla kullanımdan kaldırıldı (deprecated) — Google Play
        // Console "uçtan uca ekran" uyarısının kaynağı buydu. Edge-to-edge artık
        // Android 15+ cihazlarda varsayılan olarak zorunlu ve otomatik; eski
        // API'lerde de yukarıdaki setDecorFitsSystemWindows(false) çağrısı yeterli.
    }
}
