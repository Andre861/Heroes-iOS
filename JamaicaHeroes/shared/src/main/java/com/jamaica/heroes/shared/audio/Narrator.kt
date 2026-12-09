package com.jamaica.heroes.shared.audio

import android.content.Context
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import java.util.Locale

/**
 * Narration built on the device's offline text-to-speech engine.
 *
 * Why TTS instead of bundled MP3s: the app then ships no multi-megabyte audio,
 * works on any device with no download, and supports unlimited future copy
 * changes. If the device has no usable TTS voice the player degrades silently
 * and the read-along captions carry the story.
 */
class Narrator(context: Context) {

    private var tts: TextToSpeech? = null
    private var initialised = false
    private var pendingUtterance: Pending? = null

    private data class Pending(val text: String, val language: StorySpeech)

    /** Called when narration finishes (used to auto-advance pages). */
    var onFinished: (() -> Unit)? = null

    init {
        tts = TextToSpeech(context.applicationContext) { status ->
            initialised = status == TextToSpeech.SUCCESS
            if (initialised) {
                tts?.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
                    override fun onStart(utteranceId: String?) = Unit
                    override fun onError(utteranceId: String?) = Unit
                    override fun onDone(utteranceId: String?) {
                        if (utteranceId == UTTERANCE_ID) onFinished?.invoke()
                    }
                })
                pendingUtterance?.let { speak(it.text, it.language) }
                pendingUtterance = null
            }
        }
    }

    val isAvailable: Boolean get() = initialised

    fun speak(text: String, language: StorySpeech) {
        val engine = tts
        if (engine == null || !initialised) {
            pendingUtterance = Pending(text, language)
            return
        }
        val locale = resolveLocale(engine, language)
        engine.language = locale
        engine.setSpeechRate(if (language == StorySpeech.PATOIS) 0.92f else 0.90f)
        engine.setPitch(1.06f)
        engine.speak(text, TextToSpeech.QUEUE_FLUSH, null, UTTERANCE_ID)
    }

    private fun resolveLocale(engine: TextToSpeech, language: StorySpeech): Locale {
        if (language == StorySpeech.PATOIS) {
            // Prefer a Jamaican English voice when the engine reports one;
            // otherwise fall back to generic English and read the Patois text.
            val jm = Locale("en", "JM")
            val availability = engine.isLanguageAvailable(jm)
            if (availability == TextToSpeech.LANG_AVAILABLE ||
                availability == TextToSpeech.LANG_COUNTRY_AVAILABLE ||
                availability == TextToSpeech.LANG_COUNTRY_VAR_AVAILABLE
            ) {
                return jm
            }
        }
        return Locale.US
    }

    fun stop() {
        tts?.stop()
    }

    fun shutdown() {
        tts?.stop()
        tts?.shutdown()
        tts = null
        initialised = false
    }

    private companion object {
        const val UTTERANCE_ID = "hero-narration"
    }
}

/** Which narration voice style to use. */
enum class StorySpeech { ENGLISH, PATOIS }
