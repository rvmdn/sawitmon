extends Control

const LOGIN_BACKGROUND_VIDEO_PATH: String = "res://assets/backgrounds/home_bg_sawitmon.ogv"

@onready var background_fallback: TextureRect = $LoginBackgroundFallback
@onready var background_video: VideoStreamPlayer = $LoginBackgroundVideo
@onready var google_login_btn: Button = $VBoxContainer/GoogleLoginBtn
@onready var email_input: LineEdit = $VBoxContainer/EmailInput
@onready var request_otp_btn: Button = $VBoxContainer/RequestOtpBtn
@onready var otp_input: LineEdit = $VBoxContainer/OtpInput
@onready var verify_otp_btn: Button = $VBoxContainer/VerifyOtpBtn
@onready var status_label: Label = $VBoxContainer/StatusLabel

func _ready() -> void:
	_setup_background_video()
	google_login_btn.pressed.connect(_on_google_login_pressed)
	request_otp_btn.pressed.connect(_on_request_otp_pressed)
	verify_otp_btn.pressed.connect(_on_verify_otp_pressed)
	
	AuthSystem.login_success.connect(_on_login_success)
	AuthSystem.login_failed.connect(_on_login_failed)
	
	_check_session()

func _setup_background_video() -> void:
	if not FileAccess.file_exists(LOGIN_BACKGROUND_VIDEO_PATH):
		return

	var video_stream = ResourceLoader.load(LOGIN_BACKGROUND_VIDEO_PATH)
	if video_stream == null:
		push_warning("Login background video could not be loaded. Using PNG fallback.")
		return

	background_video.stream = video_stream
	background_video.play()
	background_fallback.hide()

func _check_session() -> void:
	status_label.text = "Checking session..."
	set_buttons_disabled(true)
	
	# Simulate checking session delay
	await get_tree().create_timer(0.5).timeout
	
	if AuthSystem.check_existing_session():
		status_label.text = "Session found! Welcome back " + AuthSystem.current_user
		await get_tree().create_timer(1.0).timeout
		_transition_to_home()
	else:
		status_label.text = "Please Login to Continue"
		set_buttons_disabled(false)

func _on_google_login_pressed() -> void:
	status_label.text = "Connecting to Google..."
	set_buttons_disabled(true)
	AuthSystem.login_with_google()

func _on_request_otp_pressed() -> void:
	var email = email_input.text.strip_edges()
	if email == "":
		status_label.text = "Please enter a valid email."
		return
		
	status_label.text = "Sending OTP to " + email + "..."
	set_buttons_disabled(true)
	
	# Request OTP
	AuthSystem.request_otp(email)
	
	# Since it's a mock, we know it takes 1s to 'send'
	await get_tree().create_timer(1.2).timeout
	
	status_label.text = "OTP sent! Check your email."
	set_buttons_disabled(false)
	
	# Swap UI to OTP verification mode
	email_input.hide()
	request_otp_btn.hide()
	otp_input.show()
	verify_otp_btn.show()

func _on_verify_otp_pressed() -> void:
	var otp = otp_input.text.strip_edges()
	if otp == "":
		status_label.text = "Please enter OTP."
		return
		
	status_label.text = "Verifying OTP..."
	set_buttons_disabled(true)
	AuthSystem.verify_otp(otp)

func _on_login_success(username: String) -> void:
	status_label.text = "Login successful! Hello, " + username
	await get_tree().create_timer(1.0).timeout
	_transition_to_home()

func _on_login_failed(reason: String) -> void:
	status_label.text = "Login failed: " + reason
	set_buttons_disabled(false)

func _transition_to_home() -> void:
	get_tree().change_scene_to_file("res://scenes/home_scene/home_scene.tscn")

func set_buttons_disabled(disabled: bool) -> void:
	google_login_btn.disabled = disabled
	request_otp_btn.disabled = disabled
	verify_otp_btn.disabled = disabled
	email_input.editable = not disabled
	otp_input.editable = not disabled
