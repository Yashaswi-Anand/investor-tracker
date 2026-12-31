package com.socialriser.investor

import android.content.Context
import android.content.res.ColorStateList
import android.graphics.drawable.GradientDrawable
import android.view.LayoutInflater
import android.view.View
import android.widget.ImageView
import android.widget.TextView
import com.google.android.gms.ads.nativead.MediaView
import com.google.android.gms.ads.nativead.NativeAd
import com.google.android.gms.ads.nativead.NativeAdView
import io.flutter.plugins.googlemobileads.NativeAdFactory

/**
 * A video ad drawn as a card, in one of two layouts: [COMPACT], no taller
 * than an IPO card with the video on the left, and [WIDE], with the video
 * across the card. The colours come from the app's theme, which the reader
 * can set apart from the phone's.
 *
 * Google serves no video to a MediaView under 120dp on either side, and
 * requires the "Ad" badge, the headline and the button to show in full.
 */
class VideoAd(
    private val context: Context,
    private val layout: Int,
) : NativeAdFactory {

    override fun createNativeAd(
        nativeAd: NativeAd,
        customOptions: MutableMap<String, Any>?,
    ): NativeAdView {
        val view = LayoutInflater.from(context)
            .inflate(layout, null) as NativeAdView

        // Dart's colours are 32-bit unsigned, so they can arrive as Long.
        fun color(name: String, fallback: Long): Int =
            ((customOptions?.get(name) as? Number)?.toLong() ?: fallback).toInt()

        val density = context.resources.displayMetrics.density
        val text = color("text", 0xFF1B1B1F)
        val muted = color("muted", 0xFF5B5B66)
        val accent = color("accent", 0xFF0B6E8F)

        view.background = GradientDrawable().apply {
            setColor(color("background", 0xFFFFFFFF))
            setStroke(density.toInt().coerceAtLeast(1), color("outline", 0xFFD5D5DD))
            cornerRadius = 20 * density
        }
        view.clipToOutline = true

        view.findViewById<TextView>(R.id.ad_badge).apply {
            setTextColor(muted)
            background = GradientDrawable().apply {
                setStroke(density.toInt().coerceAtLeast(1), muted)
                cornerRadius = 4 * density
            }
        }

        val media = view.findViewById<MediaView>(R.id.ad_media)
        view.mediaView = media
        media.mediaContent = nativeAd.mediaContent

        view.headlineView = view.findViewById<TextView>(R.id.ad_headline).apply {
            setTextColor(text)
            this.text = nativeAd.headline
        }
        view.advertiserView = view.findViewById<TextView>(R.id.ad_advertiser).apply {
            setTextColor(muted)
            showOrHide(nativeAd.advertiser ?: nativeAd.store)
        }
        // The wide layout has no body line; Google only recommends one.
        view.bodyView = view.findViewById<TextView?>(R.id.ad_body)?.apply {
            setTextColor(muted)
            // With a large font the headline and the button need the room.
            showOrHide(nativeAd.body.takeIf { resources.configuration.fontScale <= 1.1f })
        }
        view.callToActionView = view.findViewById<TextView>(R.id.ad_action).apply {
            setTextColor(color("onAccent", 0xFFFFFFFF))
            backgroundTintList = ColorStateList.valueOf(accent)
            showOrHide(nativeAd.callToAction)
        }
        view.iconView = view.findViewById<ImageView>(R.id.ad_icon).apply {
            val icon = nativeAd.icon?.drawable
            visibility = if (icon == null) View.GONE else View.VISIBLE
            setImageDrawable(icon)
        }

        view.setNativeAd(nativeAd)
        return view
    }

    private fun TextView.showOrHide(value: String?) {
        text = value
        visibility = if (value.isNullOrBlank()) View.GONE else View.VISIBLE
    }

    companion object {
        /** Named again in lib/features/ads/ad_slot.dart. */
        const val COMPACT = "compactVideo"
        const val WIDE = "wideVideo"

        val LAYOUTS = mapOf(
            COMPACT to R.layout.video_ad_compact,
            WIDE to R.layout.video_ad_wide,
        )
    }
}
