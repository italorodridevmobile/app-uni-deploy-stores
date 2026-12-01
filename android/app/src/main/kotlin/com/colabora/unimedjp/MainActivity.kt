package com.colabora.unimedjp

import android.app.KeyguardManager
import android.content.pm.PackageManager
import android.os.Build
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricManager.Authenticators.BIOMETRIC_STRONG
import androidx.biometric.BiometricManager.Authenticators.BIOMETRIC_WEAK
import androidx.biometric.BiometricManager.Authenticators.DEVICE_CREDENTIAL
import androidx.biometric.BiometricPrompt
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Biometria do login restrita a autenticadores FORTES (Classe 3).
 *
 * O plugin local_auth aceita BIOMETRIC_WEAK, o que inclui o reconhecimento
 * facial "fraco" (Classe 2) de muitos aparelhos, mais fácil de enganar com
 * foto. Aqui só entram digital e rosto Classe 3 (ex.: Pixel 4, Pixel 8+),
 * com o PIN/padrão do aparelho como alternativa no Android 11+.
 */
class MainActivity : FlutterFragmentActivity() {

    private var prompt: BiometricPrompt? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "status" -> result.success(status())
                    "authenticate" -> authenticate(
                        title = call.argument<String>("title") ?: "Verificação de identidade",
                        subtitle = call.argument<String>("subtitle"),
                        negativeText = call.argument<String>("negativeText") ?: "Usar senha",
                        result = result,
                    )
                    "verifyOwner" -> verifyOwner(
                        title = call.argument<String>("title") ?: "Verificação de identidade",
                        subtitle = call.argument<String>("subtitle"),
                        result = result,
                    )
                    "cancel" -> {
                        prompt?.cancelAuthentication()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun status(): Map<String, Any> {
        val code = BiometricManager.from(this).canAuthenticate(BIOMETRIC_STRONG)
        val state = when (code) {
            BiometricManager.BIOMETRIC_SUCCESS -> "available"
            BiometricManager.BIOMETRIC_ERROR_NONE_ENROLLED -> "noneEnrolled"
            BiometricManager.BIOMETRIC_ERROR_NO_HARDWARE -> "noHardware"
            else -> "unavailable"
        }
        val pm = packageManager
        val hasFace = Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q &&
            pm.hasSystemFeature(PackageManager.FEATURE_FACE)
        val hasFingerprint = pm.hasSystemFeature(PackageManager.FEATURE_FINGERPRINT)
        // PIN, padrão ou senha de bloqueio de tela configurados.
        val keyguard = getSystemService(KEYGUARD_SERVICE) as KeyguardManager
        return mapOf(
            "state" to state,
            "hasFace" to hasFace,
            "hasFingerprint" to hasFingerprint,
            "deviceSecure" to keyguard.isDeviceSecure,
        )
    }

    /** Login por biometria: só biometria forte (+ credencial no Android 11+). */
    private fun authenticate(
        title: String,
        subtitle: String?,
        negativeText: String,
        result: MethodChannel.Result,
    ) {
        val builder = BiometricPrompt.PromptInfo.Builder().setTitle(title)
        if (!subtitle.isNullOrEmpty()) builder.setSubtitle(subtitle)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            // Android 11+: biometria forte OU credencial do aparelho.
            builder.setAllowedAuthenticators(BIOMETRIC_STRONG or DEVICE_CREDENTIAL)
        } else {
            // STRONG | DEVICE_CREDENTIAL não é suportado antes do Android 11:
            // só biometria forte, com botão que devolve ao login por senha.
            builder.setAllowedAuthenticators(BIOMETRIC_STRONG)
            builder.setNegativeButtonText(negativeText)
        }
        show(builder.build(), result)
    }

    /**
     * Prova de presença da etapa de segurança (não é login): aceita a
     * biometria OU o PIN/padrão/senha do aparelho, inclusive em quem não tem
     * biometria cadastrada.
     */
    private fun verifyOwner(
        title: String,
        subtitle: String?,
        result: MethodChannel.Result,
    ) {
        val builder = BiometricPrompt.PromptInfo.Builder().setTitle(title)
        if (!subtitle.isNullOrEmpty()) builder.setSubtitle(subtitle)
        // Antes do Android 11 a única combinação com credencial suportada é
        // WEAK | DEVICE_CREDENTIAL. Com DEVICE_CREDENTIAL não há botão negativo.
        builder.setAllowedAuthenticators(
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                BIOMETRIC_STRONG or DEVICE_CREDENTIAL
            } else {
                BIOMETRIC_WEAK or DEVICE_CREDENTIAL
            },
        )
        show(builder.build(), result)
    }

    private fun show(info: BiometricPrompt.PromptInfo, result: MethodChannel.Result) {
        // Garante uma única resposta por chamada (o prompt pode disparar
        // erro depois de um cancelamento, por exemplo).
        var replied = false
        fun reply(value: String) {
            if (replied) return
            replied = true
            prompt = null
            result.success(value)
        }

        val callback = object : BiometricPrompt.AuthenticationCallback() {
            override fun onAuthenticationSucceeded(res: BiometricPrompt.AuthenticationResult) {
                reply("success")
            }

            override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
                when (errorCode) {
                    BiometricPrompt.ERROR_USER_CANCELED,
                    BiometricPrompt.ERROR_NEGATIVE_BUTTON,
                    BiometricPrompt.ERROR_CANCELED -> reply("cancelled")
                    BiometricPrompt.ERROR_LOCKOUT,
                    BiometricPrompt.ERROR_LOCKOUT_PERMANENT -> reply("lockout")
                    else -> reply("error:$errorCode")
                }
            }

            // onAuthenticationFailed = uma leitura não reconhecida; o prompt
            // continua aberto para nova tentativa, então não respondemos.
        }

        try {
            val p = BiometricPrompt(this, ContextCompat.getMainExecutor(this), callback)
            prompt = p
            p.authenticate(info)
        } catch (e: Exception) {
            reply("error:exception")
        }
    }

    companion object {
        private const val CHANNEL = "br.com.unimedjp.colabora/biometric"
    }
}
