// MainActivity.kt
// Va en: android/app/src/main/kotlin/com/edujgl/control_samsung/MainActivity.kt
//
// Le da a la app acceso al emisor infrarrojo del celular, para manejar el
// TV de la pieza. Flutter le pide por el canal "control_samsung/ir":
// - hasEmitter: ¿este celular tiene emisor infrarrojo?
// - transmit: manda una ráfaga (frecuencia y tiempos en microsegundos).
//
// Desarrollado by Edujgl (Tumba)

package com.edujgl.control_samsung

import android.content.Context
import android.hardware.ConsumerIrManager
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    // Las ráfagas salen de a una, en orden, sin trabar la pantalla.
    private val irThread = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "control_samsung/ir")
            .setMethodCallHandler { call, result ->
                val ir = getSystemService(Context.CONSUMER_IR_SERVICE) as? ConsumerIrManager
                when (call.method) {
                    "hasEmitter" -> result.success(ir?.hasIrEmitter() == true)
                    "transmit" -> {
                        if (ir == null || !ir.hasIrEmitter()) {
                            result.error("NO_IR", "Este celular no tiene emisor infrarrojo", null)
                            return@setMethodCallHandler
                        }
                        val frequency = call.argument<Int>("frequency") ?: 38000
                        val list = call.argument<List<Int>>("pattern")
                        if (list == null || list.isEmpty()) {
                            result.error("BAD_PATTERN", "Ráfaga vacía", null)
                            return@setMethodCallHandler
                        }
                        val pattern = list.toIntArray()
                        irThread.execute {
                            try {
                                ir.transmit(frequency, pattern)
                                mainHandler.post { result.success(true) }
                            } catch (e: Exception) {
                                mainHandler.post { result.error("IR_FAIL", e.message, null) }
                            }
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        irThread.shutdown()
        super.onDestroy()
    }
}
