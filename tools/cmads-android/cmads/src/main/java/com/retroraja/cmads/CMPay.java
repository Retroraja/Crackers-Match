package com.retroraja.cmads;

import android.app.Activity;
import androidx.annotation.NonNull;
import com.android.billingclient.api.AcknowledgePurchaseParams;
import com.android.billingclient.api.BillingClient;
import com.android.billingclient.api.BillingClientStateListener;
import com.android.billingclient.api.BillingFlowParams;
import com.android.billingclient.api.BillingResult;
import com.android.billingclient.api.ConsumeParams;
import com.android.billingclient.api.PendingPurchasesParams;
import com.android.billingclient.api.ProductDetails;
import com.android.billingclient.api.Purchase;
import com.android.billingclient.api.QueryProductDetailsParams;
import com.android.billingclient.api.QueryPurchasesParams;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import org.json.JSONArray;
import org.json.JSONObject;

/**
 * Coin packs through Google Play Billing (17 Dec, code 15).
 * The game never shows a pack until Google has returned it with a price. A purchase is reported to the game
 * ("pay_bought"); the game gives the coins, saves, and only then calls done() so Google closes it.
 * Anything not closed (the app was killed, a slow payment) is reported again at the next start or return to the game.
 */
class CMPay {
    interface Out { void send(String signal, Object value); }

    private final Out out;
    private BillingClient client;
    private String[] ids = new String[0];
    private boolean connecting;
    private final Map<String, ProductDetails> details = new HashMap<>();

    CMPay(Out out) { this.out = out; }

    void init(Activity a, String csv) {
        ids = csv.split(",");
        details.clear();   // the game started (again): tell it the prices again
        if (client == null) {
            client = BillingClient.newBuilder(a.getApplicationContext())
                .setListener((r, list) -> {
                    int code = r.getResponseCode();
                    if (code == BillingClient.BillingResponseCode.OK && list != null) {
                        for (Purchase p : list) report(p);
                    } else if (code == BillingClient.BillingResponseCode.ITEM_ALREADY_OWNED) {
                        check();
                        out.send("pay_fail", code);
                    } else {
                        out.send("pay_fail", code);
                    }
                })
                .enablePendingPurchases(PendingPurchasesParams.newBuilder().enableOneTimeProducts().build())
                .enableAutoServiceReconnection()
                .build();
        }
        refresh();
    }

    /** Ask Google again for the products (if we have none yet) and for purchases that are not closed. */
    void refresh() {
        if (client == null || connecting) return;
        if (client.isReady()) {
            if (details.isEmpty()) products();
            check();
            return;
        }
        connecting = true;
        client.startConnection(new BillingClientStateListener() {
            @Override public void onBillingSetupFinished(@NonNull BillingResult r) {
                connecting = false;
                if (r.getResponseCode() != BillingClient.BillingResponseCode.OK) return;
                products();
                check();
            }
            @Override public void onBillingServiceDisconnected() { connecting = false; }
        });
    }

    private void products() {
        List<QueryProductDetailsParams.Product> q = new ArrayList<>();
        for (String id : ids)
            q.add(QueryProductDetailsParams.Product.newBuilder().setProductId(id).setProductType(BillingClient.ProductType.INAPP).build());
        client.queryProductDetailsAsync(QueryProductDetailsParams.newBuilder().setProductList(q).build(), (r, res) -> {
            if (r.getResponseCode() != BillingClient.BillingResponseCode.OK) return;
            JSONArray arr = new JSONArray();
            for (ProductDetails d : res.getProductDetailsList()) {
                ProductDetails.OneTimePurchaseOfferDetails o = offer(d);
                if (o == null) continue;
                details.put(d.getProductId(), d);
                try {
                    arr.put(new JSONObject().put("id", d.getProductId()).put("price", o.getFormattedPrice()));
                } catch (Exception e) { /* skip this one */ }
            }
            out.send("pay_products", arr.toString());
        });
    }

    private static ProductDetails.OneTimePurchaseOfferDetails offer(ProductDetails d) {
        ProductDetails.OneTimePurchaseOfferDetails o = d.getOneTimePurchaseOfferDetails();
        if (o != null) return o;
        List<ProductDetails.OneTimePurchaseOfferDetails> l = d.getOneTimePurchaseOfferDetailsList();
        return l != null && !l.isEmpty() ? l.get(0) : null;
    }

    void check() {
        if (client == null || !client.isReady()) return;
        client.queryPurchasesAsync(QueryPurchasesParams.newBuilder().setProductType(BillingClient.ProductType.INAPP).build(), (r, list) -> {
            if (r.getResponseCode() != BillingClient.BillingResponseCode.OK) return;
            for (Purchase p : list)
                if (p.getPurchaseState() == Purchase.PurchaseState.PURCHASED) report(p);
        });
    }

    private void report(Purchase p) {
        int st = p.getPurchaseState();
        if (st != Purchase.PurchaseState.PURCHASED) {
            if (st == Purchase.PurchaseState.PENDING) out.send("pay_fail", -100);   // paid later: no coins yet
            return;
        }
        for (String id : p.getProducts()) {
            try {
                out.send("pay_bought", new JSONObject().put("id", id).put("token", p.getPurchaseToken())
                    .put("n", Math.max(1, p.getQuantity())).put("ack", p.isAcknowledged()).toString());
            } catch (Exception e) { /* reported again at the next start */ }
        }
    }

    boolean buy(Activity a, String id) {
        ProductDetails d = details.get(id);
        if (client == null || d == null) return false;
        BillingFlowParams.ProductDetailsParams.Builder b = BillingFlowParams.ProductDetailsParams.newBuilder().setProductDetails(d);
        ProductDetails.OneTimePurchaseOfferDetails o = offer(d);
        String tok = o != null ? o.getOfferToken() : null;
        if (tok != null && !tok.isEmpty()) b.setOfferToken(tok);
        a.runOnUiThread(() -> {
            BillingResult r = client.launchBillingFlow(a, BillingFlowParams.newBuilder()
                .setProductDetailsParamsList(Collections.singletonList(b.build())).build());
            if (r.getResponseCode() != BillingClient.BillingResponseCode.OK) {
                if (r.getResponseCode() == BillingClient.BillingResponseCode.ITEM_ALREADY_OWNED) check();
                out.send("pay_fail", r.getResponseCode());
            }
        });
        return true;
    }

    /** The coins are given and saved: coin packs are used up (can be bought again), the starter pack is kept (once only). */
    void done(String token, boolean useUp) {
        if (client == null) return;
        if (useUp)
            client.consumeAsync(ConsumeParams.newBuilder().setPurchaseToken(token).build(), (r, t) -> { });
        else
            client.acknowledgePurchase(AcknowledgePurchaseParams.newBuilder().setPurchaseToken(token).build(), r -> { });
    }
}
