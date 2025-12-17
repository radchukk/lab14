package com.example.lab14

import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class MainActivity: FlutterActivity() {
    // Унікальне ім'я каналу (має співпадати з тим, що у Flutter)
    private val CHANNEL = "com.example.lab14/time"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
                call, result ->
            // Перевіряємо, чи Flutter просить саме час
            if (call.method == "getCurrentTime") {
                val time = getTime()
                result.success(time) // Відправляємо результат назад у Flutter
            } else {
                result.notImplemented()
            }
        }
    }

    // Функція на Kotlin для отримання часу
    private fun getTime(): String {
        val sdf = SimpleDateFormat("HH:mm:ss", Locale.getDefault())
        return sdf.format(Date())
    }
}