extends Control
const D = preload("res://ui/dashboard.gd")
const Economy = preload("res://core/economy.gd")
const SERVER: = "http://127.0.0.1:8787"
var http: = HTTPRequest.new()
var email: = LineEdit.new()
var password: = LineEdit.new()
var token: = ""
var status: = ""
var pending: = ""
var confirm: = false
var app

func enabled() -> bool:
	return OS.is_debug_build() and not OS.has_feature("android") and "--local-account" in OS.get_cmdline_user_args()

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	http.timeout = 6
	http.max_redirects = 0
	http.body_size_limit = 2048
	http.request_completed.connect(completed)
	add_child(http)
	for field in [email, password]:
		field.add_theme_font_size_override("font_size", 24)
		field.max_length = 128
		field.context_menu_enabled = false
		add_child(field)
	email.placeholder_text = "Test email address"
	email.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_EMAIL_ADDRESS
	password.placeholder_text = "Test password  /  12 or more characters"
	password.secret = true
	password.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_PASSWORD
	hide()

func leave():
	http.cancel_request()
	if pending == "logout": token = ""
	pending = ""
	status = ""
	confirm = false
	for field in [password, email]:
		field.release_focus()
		field.clear()
	hide()

func send(id: String):
	if pending != "" or not enabled(): return
	var headers: = PackedStringArray(["Content-Type: application/json"])
	var body: = {}
	var route: = id
	if id in ["signup", "login"]:
		if password.text.length() < 12 or "@" not in email.text:
			status = "Enter a test email and a password of at least 12 characters."
			return
		body = {"email": email.text.strip_edges(), "password": password.text}
		password.clear()
		password.release_focus()
		email.release_focus()
	else:
		if token == "": return
		headers.append("Authorization: Bearer " + token)
		if id == "checkout":
			if not confirm:
				confirm = true
				status = "Simulated checkout only. No real money will be charged."
				return
			confirm = false
			route = "sandbox/checkout"
			body = {"product": "demo_250"}
	pending = id
	status = "Contacting local test server..."
	if http.request(SERVER + "/" + route, headers, HTTPClient.METHOD_POST, JSON.stringify(body)) != OK:
		completed(-1, 0, [], PackedByteArray())

func completed(result, code, _headers, bytes):
	var id: = pending
	pending = ""
	if id == "": return
	if id == "logout":
		token = ""
		confirm = false
		status = "Signed out on this device"
		return
	if result != HTTPRequest.RESULT_SUCCESS:
		status = "Local server unavailable. Back returns to offline play."
		return
	if code != 200:
		if code == 401: token = ""
		status = "Try again in a minute." if code == 429 else "Check your details or sign in again."
		return
	var data = JSON.parse_string(bytes.get_string_from_utf8())
	status = "Invalid test server reply"
	if typeof(data) != TYPE_DICTIONARY: return
	if id in ["login", "signup"] and typeof(data.get("token")) == TYPE_STRING and data.token.length() == 43:
		token = data.token
		email.clear()
		status = "Test session active. Career stays on this device."
	elif id == "checkout" and data.get("sandbox") == true and data.get("product") == "demo_250" and typeof(data.get("receipt")) == TYPE_STRING and data.receipt.length() == 32:
		status = Economy.test_pack(app.career)

func draw_panel(ui):
	var x: float = ui.margin + 32
	var y: float = (ui.size.y - 640) * 0.5
	ui.draw_rect(Rect2(0, 0, ui.size.x, ui.size.y), Color("0b171df7"))
	D.text(ui, x, y + 51, "DRIVER ACCOUNT", 53, D.WHITE, true)
	D.text(ui, x, y + 94, "DEVELOPMENT ONLY    /    LOCAL SERVER    /    USE TEST DETAILS", 21, D.GOLD)
	email.visible = token == ""
	password.visible = token == ""
	if token == "":
		email.position = Vector2(x, y + 126)
		password.position = Vector2(x, y + 206)
		for field in [email, password]: field.size = Vector2(590, 63)
		if pending == "":
			D.tile(ui, "login", Rect2(x, y + 294, 281, 66), "SIGN IN", "", true)
			D.tile(ui, "signup", Rect2(x + 300, y + 294, 290, 66), "CREATE ACCOUNT")
	else:
		D.text(ui, x, y + 175, "250 TEST COINS", 43, D.WHITE, true)
		D.text(ui, x, y + 223, "One sandbox pack per account and local career. No charges.", 23)
		if pending == "":
			if not app.career.save.data.test_pack:
				D.tile(ui, "checkout", Rect2(x, y + 282, 338, 70), "CONFIRM TEST PACK" if confirm else "TEST CHECKOUT", "", true)
			else: D.text(ui, x, y + 326, "PACK COLLECTED", 26, D.GOLD)
			D.tile(ui, "logout", Rect2(x + 368, y + 282, 222, 70), "SIGN OUT")
	D.text(ui, x, y + 409, status, 24, D.GOLD)
	D.text(ui, x, y + 464, "Optional developer connection via USB and ADB. No email will be sent.", 22)
	D.text(ui, x, y + 499, "Offline play, coins and vehicle unlocks work without an account.", 22)
	D.tile(ui, "back", Rect2(x, y + 555, 225, 68), "BACK")
