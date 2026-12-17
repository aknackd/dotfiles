return {
	main_mod = "SUPER",
	programs = {
		terminal = os.getenv("TERMINAL") or "ghostty",
		menu = "rofi -show drun",
		launcher = "vicinae toggle",
	},
}
