package com.retroraja.cmads;

import android.app.Activity;
import android.content.Context;
import android.os.VibrationEffect;
import android.os.Vibrator;
import android.os.VibratorManager;
import android.content.pm.PackageManager;
import android.os.Build;
import android.view.View;
import androidx.annotation.NonNull;
import com.google.android.gms.ads.AdError;
import com.google.android.gms.ads.AdRequest;
import com.google.android.gms.ads.FullScreenContentCallback;
import com.google.android.gms.ads.LoadAdError;
import com.google.android.gms.ads.MobileAds;
import com.google.android.gms.ads.rewarded.RewardedAd;
import com.google.android.gms.ads.rewarded.RewardedAdLoadCallback;
import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.SignalInfo;
import org.godotengine.godot.plugin.UsedByGodot;
import java.util.HashSet;
import java.util.Set;

/** Rewarded video ads for Crackers Match (same behaviour as the web build's MainActivity). */
public class CMAds extends GodotPlugin {
    /** Google's public test unit. Swap for the real rewarded ad unit before release. */
    private static final String REWARDED_UNIT = "ca-app-pub-3940256099942544/5224354917";
    /** While on Google test ads, closing the ad still gives the reward so testing can continue. */
    private static final boolean TEST_ADS = true;
    private RewardedAd rewarded;
    private boolean earned;
    private boolean started;

    public CMAds(Godot godot) { super(godot); }

    @NonNull @Override public String getPluginName() { return "CMAds"; }

    @NonNull @Override public Set<SignalInfo> getPluginSignals() {
        Set<SignalInfo> s = new HashSet<>();
        s.add(new SignalInfo("ad_done", Boolean.class));
        return s;
    }

    @UsedByGodot public void init() {
        final Activity a = getActivity();
        if (a == null || started) return;
        started = true;
        a.runOnUiThread(() -> MobileAds.initialize(a, st -> loadAd()));
    }

    private void loadAd() {
        final Activity a = getActivity();
        if (a == null) return;
        a.runOnUiThread(() -> RewardedAd.load(a, REWARDED_UNIT, new AdRequest.Builder().build(), new RewardedAdLoadCallback() {
            @Override public void onAdLoaded(@NonNull RewardedAd ad) { rewarded = ad; }
            @Override public void onAdFailedToLoad(@NonNull LoadAdError e) { rewarded = null; }
        }));
    }

    @UsedByGodot public boolean ready() { return rewarded != null; }

    @UsedByGodot public void showAd() {
        final Activity a = getActivity();
        if (a == null) { emitSignal("ad_done", false); return; }
        a.runOnUiThread(() -> {
            if (rewarded == null) { emitSignal("ad_done", false); loadAd(); return; }
            earned = false;
            rewarded.setFullScreenContentCallback(new FullScreenContentCallback() {
                @Override public void onAdDismissedFullScreenContent() { bars(a, false); rewarded = null; emitSignal("ad_done", earned || TEST_ADS); loadAd(); }
                @Override public void onAdFailedToShowFullScreenContent(@NonNull AdError e) { bars(a, false); rewarded = null; emitSignal("ad_done", false); loadAd(); }
            });
            // 25 Nov: the phone's time/battery strip shows ONLY while the ad is open (so the ad's X sits just below
            // it, never hidden); black status/navigation bars and window behind, so the game never shows through
            bars(a, true);
            rewarded.setImmersiveMode(false);
            rewarded.show(a, item -> earned = true);
        });
    }

    @SuppressWarnings("deprecation")
    private void bars(Activity a, boolean ad) {
        try {
            android.view.Window w = a.getWindow();
            View d = w.getDecorView();
            if (ad) {
                w.setStatusBarColor(android.graphics.Color.BLACK);
                w.setNavigationBarColor(android.graphics.Color.BLACK);
                w.setBackgroundDrawable(new android.graphics.drawable.ColorDrawable(android.graphics.Color.BLACK));
                d.setSystemUiVisibility(View.SYSTEM_UI_FLAG_VISIBLE);
            } else {
                d.setSystemUiVisibility(View.SYSTEM_UI_FLAG_LAYOUT_STABLE | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION
                    | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN | View.SYSTEM_UI_FLAG_HIDE_NAVIGATION
                    | View.SYSTEM_UI_FLAG_FULLSCREEN | View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY);
            }
        } catch (Exception e) { /* never block the ad */ }
    }

    @UsedByGodot public void askNotify() {
        final Activity a = getActivity();
        if (a == null) return;
        a.runOnUiThread(() -> {
            if (Build.VERSION.SDK_INT >= 33 && a.checkSelfPermission("android.permission.POST_NOTIFICATIONS") != PackageManager.PERMISSION_GRANTED)
                a.requestPermissions(new String[]{"android.permission.POST_NOTIFICATIONS"}, 7);
        });
    }

    // 5 Dec: crisp phone haptics (like Dream Mania) instead of plain buzzes.
    // kind: swap (soft rising slide, then a tick when the crackers settle), match, land, special, big, ui
    private Vibrator vib;
    private Vibrator vibrator(Activity a) {
        if (vib != null) return vib;
        try {
            if (Build.VERSION.SDK_INT >= 31) {
                VibratorManager vm = (VibratorManager) a.getSystemService(Context.VIBRATOR_MANAGER_SERVICE);
                vib = vm != null ? vm.getDefaultVibrator() : null;
            } else {
                vib = (Vibrator) a.getSystemService(Context.VIBRATOR_SERVICE);
            }
        } catch (Exception e) { vib = null; }
        return vib;
    }

    @UsedByGodot public boolean hasHaptics() { return true; }

    @UsedByGodot public void haptic(String kind) {
        final Activity a = getActivity();
        if (a == null) return;
        Vibrator v = vibrator(a);
        if (v == null || !v.hasVibrator()) return;
        try {
            if (Build.VERSION.SDK_INT >= 31 && v.areAllPrimitivesSupported(VibrationEffect.Composition.PRIMITIVE_TICK,
                    VibrationEffect.Composition.PRIMITIVE_CLICK, VibrationEffect.Composition.PRIMITIVE_QUICK_RISE)) {
                VibrationEffect.Composition c = VibrationEffect.startComposition();
                switch (kind) {
                    case "swap":
                        c.addPrimitive(VibrationEffect.Composition.PRIMITIVE_QUICK_RISE, 0.18f);
                        c.addPrimitive(VibrationEffect.Composition.PRIMITIVE_TICK, 0.55f, 70);
                        break;
                    case "match": c.addPrimitive(VibrationEffect.Composition.PRIMITIVE_CLICK, 0.45f); break;
                    case "land": c.addPrimitive(VibrationEffect.Composition.PRIMITIVE_TICK, 0.35f); break;
                    case "special": c.addPrimitive(VibrationEffect.Composition.PRIMITIVE_CLICK, 0.8f); break;
                    case "big":
                        c.addPrimitive(VibrationEffect.Composition.PRIMITIVE_CLICK, 1.0f);
                        c.addPrimitive(VibrationEffect.Composition.PRIMITIVE_TICK, 0.6f, 40);
                        break;
                    // 7 Dec: special hits
                    case "hit": c.addPrimitive(VibrationEffect.Composition.PRIMITIVE_CLICK, 0.85f); break;
                    case "zip":
                        c.addPrimitive(VibrationEffect.Composition.PRIMITIVE_QUICK_RISE, 0.45f);
                        c.addPrimitive(VibrationEffect.Composition.PRIMITIVE_TICK, 0.7f, 30);
                        break;
                    case "ripple":
                        c.addPrimitive(VibrationEffect.Composition.PRIMITIVE_TICK, 0.5f);
                        c.addPrimitive(VibrationEffect.Composition.PRIMITIVE_TICK, 0.55f, 55);
                        c.addPrimitive(VibrationEffect.Composition.PRIMITIVE_TICK, 0.6f, 55);
                        c.addPrimitive(VibrationEffect.Composition.PRIMITIVE_CLICK, 1.0f, 60);
                        break;
                    case "thump":
                        c.addPrimitive(VibrationEffect.Composition.PRIMITIVE_CLICK, 1.0f);
                        c.addPrimitive(VibrationEffect.Composition.PRIMITIVE_QUICK_RISE, 0.8f, 20);
                        c.addPrimitive(VibrationEffect.Composition.PRIMITIVE_CLICK, 1.0f, 40);
                        break;
                    default: c.addPrimitive(VibrationEffect.Composition.PRIMITIVE_TICK, 0.5f); break;
                }
                v.vibrate(c.compose());
                return;
            }
            if (Build.VERSION.SDK_INT >= 29 && !kind.equals("swap")) {
                int fx;
                switch (kind) {
                    case "land": case "ui": fx = VibrationEffect.EFFECT_TICK; break;
                    case "big": case "thump": case "ripple": fx = VibrationEffect.EFFECT_HEAVY_CLICK; break;
                    case "zip": fx = VibrationEffect.EFFECT_DOUBLE_CLICK; break;
                    default: fx = VibrationEffect.EFFECT_CLICK; break;
                }
                v.vibrate(VibrationEffect.createPredefined(fx));
                return;
            }
            if (Build.VERSION.SDK_INT >= 26) {
                if (kind.equals("swap")) {
                    // soft ramp ~100 ms (old phones)
                    v.vibrate(VibrationEffect.createWaveform(new long[]{0, 30, 30, 40}, new int[]{0, 25, 45, 80}, -1));
                } else {
                    boolean heavy = kind.equals("big") || kind.equals("thump") || kind.equals("ripple");
                    boolean mid = kind.equals("special") || kind.equals("hit") || kind.equals("zip");
                    int ms = heavy ? 45 : (mid ? 25 : (kind.equals("match") ? 14 : 8));
                    int amp = heavy ? 230 : (mid ? 160 : (kind.equals("match") ? 90 : 50));
                    v.vibrate(VibrationEffect.createOneShot(ms, amp));
                }
                return;
            }
            v.vibrate(kind.equals("big") ? 40 : 15);
        } catch (Exception e) { /* never crash for a buzz */ }
    }
}
