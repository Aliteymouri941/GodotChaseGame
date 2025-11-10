extends CharacterBody2D

var SPEED = 50

#گرانش
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var player
var chase = false

func _ready():
	get_node("AnimatedSprite2D").play("Idle")
func _physics_process(delta):
	
	velocity.y += gravity * delta
	if chase == true:
		if get_node("AnimatedSprite2D").animation != "Death":
			get_node("AnimatedSprite2D").play("Jump")
		player = get_node("../../Player/Player")
		#دشمن همیشه سمت بازیکن نگاه میکنه
		var direction = (player.position - self.position).normalized()
		if direction.x > 0:
			get_node("AnimatedSprite2D").flip_h = true
		else:
			get_node("AnimatedSprite2D").flip_h = false
			#سرعت حرکت دشمن به سمت کاراکترت
		velocity.x = direction.x * SPEED
	else:
		if get_node("AnimatedSprite2D").animation != "Death":
			get_node("AnimatedSprite2D").play("Idle")
		velocity.x = 0
				# گودوت حرکت و گرانش رو به‌صورت طبیعی اعمال کنه
	move_and_slide()
	
	#این تابع به یه Signal (سیگنال) وصل شده که از یه نود مثل Area2D یا CollisionShape2D میاد.
	#وقتی یه جسم (Body) وارد اون محدوده تشخیص می‌شه، این تابع خودکار اجرا می‌شه
	
func _on_player_detection_body_entered(body):
	if body.name == "Player":
		chase = true
func _on_player_detection_body_exited(body):
	if body.name == "Player":
		chase = false


func _on_player_death_body_entered(body):
	if body.name == "Player":
		death()
func _on_player_collison_body_entered(body):
	if body.name == "Player":
		Game.playerHP -= 3
		death()
func death():
	Game.Gold += 5
	Utils.saveGame() #ذخیره سازی بازی
	chase = false
	get_node("AnimatedSprite2D").play("Death")    #یعنی وقتی کاراکتر یا دشمن می‌میره، تصویر یا حرکت مرگش نمایش داده می‌شه
	await get_node("AnimatedSprite2D").animation_finished  #یعنی وقتی کاراکتر یا دشمن می‌میره، تصویر یا حرکت مرگش نمایش داده می‌شه
	self.queue_free()#این دستور این نود (Node) خودش رو از صحنه حذف می‌کنه
