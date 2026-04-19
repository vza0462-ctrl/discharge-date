package com.example.dem_ngay_het_yeu

import com.android.installreferrer.api.InstallReferrerClient
import com.android.installreferrer.api.InstallReferrerStateListener
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "dem_ngay_het_yeu/install_referrer"
        ).setMethodCallHandler { call, result ->
            if (call.method == "getInstallReferrer") {
                readInstallReferrer(result)
            } else {
                result.notImplemented()
            }
        }
    }

    private fun readInstallReferrer(result: MethodChannel.Result) {
        val referrerClient = InstallReferrerClient.newBuilder(this).build()
        var completed = false

        fun finish(referrer: String?) {
            if (!completed) {
                completed = true
                result.success(referrer)
            }

            try {
                referrerClient.endConnection()
            } catch (_: Exception) {
            }
        }

        referrerClient.startConnection(
            object : InstallReferrerStateListener {
                override fun onInstallReferrerSetupFinished(responseCode: Int) {
                    if (responseCode != InstallReferrerClient.InstallReferrerResponse.OK) {
                        finish(null)
                        return
                    }

                    try {
                        finish(referrerClient.installReferrer.installReferrer)
                    } catch (_: Exception) {
                        finish(null)
                    }
                }

                override fun onInstallReferrerServiceDisconnected() {
                    finish(null)
                }
            }
        )
    }
}
