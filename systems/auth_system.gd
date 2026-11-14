extends Node

const SESSION_PATH: String = "user://session.json"

signal login_success(username: String)
signal login_failed(reason: String)

var is_logged_in: bool = false
var current_user: String = ""

# Mock OTP storage for verification
var _mock_otp: String = ""
var _mock_email: String = ""

func check_existing_session() -> bool:
	if FileAccess.file_exists(SESSION_PATH):
		var file = FileAccess.open(SESSION_PATH, FileAccess.READ)
		if file:
			var json_string = file.get_as_text()
			file.close()
			
			var json = JSON.new()
			if json.parse(json_string) == OK:
				var data = json.data
				if data.has("user"):
					current_user = data["user"]
					is_logged_in = true
					return true
	return false

func login_with_google() -> void:
	print("Simulating Google Login API...")
	# Simulate network delay
	await get_tree().create_timer(1.0).timeout 
	
	_on_auth_success("Player_Google")

func request_otp(email: String) -> void:
	print("Requesting OTP for email: ", email)
	_mock_email = email
	_mock_otp = "1234" # Static for MVP
	
	# Simulate delay
	await get_tree().create_timer(1.0).timeout
	print("OTP has been sent! (Use 1234 for MVP)")

func verify_otp(code: String) -> void:
	print("Verifying OTP...")
	await get_tree().create_timer(0.5).timeout
	
	if code == _mock_otp:
		_on_auth_success(_mock_email)
	else:
		login_failed.emit("Invalid OTP code.")

func _on_auth_success(username: String) -> void:
	is_logged_in = true
	current_user = username
	
	# Save session
	var file = FileAccess.open(SESSION_PATH, FileAccess.WRITE)
	if file:
		var json = JSON.stringify({"user": username}, "\t")
		file.store_string(json)
		file.close()
		
	login_success.emit(current_user)

func logout() -> void:
	is_logged_in = false
	current_user = ""
	if FileAccess.file_exists(SESSION_PATH):
		var dir = DirAccess.open("user://")
		dir.remove("session.json")
