# 17 Dec (code 15): coin packs with real money, Google Play Billing (CMAds plugin, CMPay.java).
# The Shop shows a pack ONLY when Google has returned it with a price. Coins are given and saved first, then the
# purchase is closed. Every purchase token is remembered (S.paid), so nothing is ever given twice; a purchase that was
# not closed (app killed, paid later) comes again at the next start or when the player returns to the game.
extends Node
class_name CoinPay

# c = coins, inv = boosters; once = can be bought one time only (Google keeps it)
const PACKS := {
	"starter_pack": {"c": 1000, "inv": {"rocket": 2, "matchbox": 2, "chakra": 2, "atom": 2}, "once": true, "test": "₹49"},
	"coins_1000": {"c": 1000, "test": "₹89"},
	"coins_2800": {"c": 2800, "test": "₹199"},
	"coins_6500": {"c": 6500, "test": "₹449"},
	"coins_15000": {"c": 15000, "test": "₹899"},
}
var app
var price := {}          # pack id -> price text from Google
var fake := false        # test APK only (RELEASE false): no Google products, the packs are free
var busy := 0.0

func start(a) -> void:
	app = a
	if app.ads:
		app.ads.connect("pay_products", _products)
		app.ads.connect("pay_bought", _bought)
		app.ads.connect("pay_fail", _fail)
		app.ads.payInit(",".join(PACKS.keys()))
	if not app.RELEASE:
		# 17 Dec: so the packs can be seen and tried in the test APK; the Play version (RELEASE true) never gets here
		get_tree().create_timer(6.0 if app.ads else 0.1).timeout.connect(func():
			if price.is_empty():
				fake = true
				for id in PACKS:
					price[id] = PACKS[id].test)

func _process(dt: float) -> void:
	busy = maxf(0.0, busy - dt)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED and app and app.ads:
		busy = minf(busy, 1.0)
		app.ads.payRefresh()

func can(id: String) -> bool:
	return price.has(id) and not (PACKS[id].get("once", false) and int(app.S.get("starter", 0)) > 0)

func any() -> bool:
	for id in PACKS:
		if can(id):
			return true
	return false

func buy(id: String) -> void:
	if busy > 0.0 or not can(id):
		return
	busy = 3.0
	app.sfx.play("ui_tab", 0.6)
	if fake:
		_bought(JSON.stringify({"id": id, "token": "test%d" % Time.get_ticks_usec(), "n": 1}))
		app.toast28("Test only: no money taken")
		return
	if not app.ads.payBuy(id):
		app.toast28("The shop is not ready. Try again soon.")

func _products(js: String) -> void:
	var a = JSON.parse_string(js)
	if not (a is Array):
		return
	var got := {}
	for p in a:
		if p is Dictionary and PACKS.has(str(p.get("id", ""))) and str(p.get("price", "")) != "":
			got[str(p.id)] = str(p.price)
	if got.is_empty() and fake:
		return
	fake = false
	price = got
	_refresh()

func _bought(js: String) -> void:
	var p = JSON.parse_string(js)
	if not (p is Dictionary) or not PACKS.has(str(p.get("id", ""))) or str(p.get("token", "")) == "":
		return
	var id := str(p.id)
	var tok := str(p.token)
	var k: Dictionary = PACKS[id]
	var once: bool = k.get("once", false)
	var S: Dictionary = app.S
	var paid: Array = S.get("paid", [])
	busy = 0.0
	if not paid.has(tok):
		var n := maxi(1, int(p.get("n", 1)))
		if not S.has("inv"):
			S.inv = {}
		S.coins = int(S.get("coins", 0)) + int(k.c) * n
		for b in k.get("inv", {}):
			app.add_inv(b, int(k.inv[b]) * n)
		if once:
			S.starter = 1
		paid.append(tok)
		while paid.size() > 200:
			paid.pop_front()
		S.paid = paid
		if app.cloud == null or not app.cloud.signed:
			S.paid_here = int(S.get("paid_here", 0)) + int(k.c) * n   # not in the cloud yet: kept if a cloud save is loaded
		app.save()
		if app.cloud:
			app.cloud.push()
		app.sfx.play("fanfare", 0.6)
		app.toast28("+%s coins! Thank you!" % app._commas(int(k.c) * n))
		_refresh()
	if fake or app.ads == null:
		return
	if not once:
		app.ads.payDone(tok, true)
	elif not bool(p.get("ack", false)):
		app.ads.payDone(tok, false)

func _fail(code: int) -> void:
	busy = 0.0
	if code == -100:
		app.toast28("Payment is on the way. Your coins come when it is done.")
	elif code != 1 and code != 7:
		app.toast28("The payment did not go through. Please try again.")

func _refresh() -> void:
	if app.home_ui == null:
		return
	app.home_ui.refresh_top()
	var m = app.home_ui.menu
	if m and m.pages.has("shop") and m.pages.shop.visible:
		m._fill_shop(m.pages.shop)
