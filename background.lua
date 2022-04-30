-- background and logo

k_ground = 128 - 2*8
k_mountain = k_ground - 8

-- background

bg = {
	init = function(this)
		this.sky_clr = 12
		this.mountain_clr = 13

		-- alternates height, distance
		this.clouds = {
			rnd_int(32),
			rnd_int(20) + 12,
			rnd_int(32),
			rnd_int(20) + 12,
			rnd_int(32),
			rnd_int(20) + 12,
		}

		-- alternates height, distance
		this.big_mountains = {
			rnd_int(2) + 4,
			rnd_int(12),
			rnd_int(2) + 4,
			rnd_int(12),
			rnd_int(2) + 4,
			rnd_int(12),
		}

		this.mountains = {
			rnd_int(16),
			rnd_int(18),
			rnd_int(8)
		}
		
		this.cloud_spr = 68
		this.mountain_spr = 64
	end,
	update = function(this)
	end,
	draw = function(this)
		rectfill(0,0,128,128,this.sky_clr)
		
		palt(12,true)
		
		-- draw clouds
		local clouds_dx = 0
		for i=0,((count(this.clouds)/2)-1) do
			local height = this.clouds[i*2 + 1]
			local dist = this.clouds[i*2 + 2]
			
			srand(i)
			
			clouds_dx += dist
			spr(71, clouds_dx - stage.offset * 0.025, 64 - height, 3, 2, rnd_int(2) == 1)
			clouds_dx += 3*8
		end
		
		-- draw big mountains
		rectfill(0,k_mountain-3,128,128,1)
		
		local big_mount_dx = -24
		for i=0,((count(this.big_mountains)/2)-1) do
			local height = this.big_mountains[i*2 + 1]
			local dist = this.big_mountains[i*2 + 2]

			for j=0,height-2 do
				local y = k_mountain - 8*j

				srand(y)
				
				local side_spr = (rnd_int(2) + 1) and 68 or (rnd_int(2) == 1 and 69 or 70)
				local top_spr = (rnd_int(2) + 1) and 85 or 84

				-- add parallax
				local x1 = big_mount_dx + 8*j - stage.offset * 0.05
				local x2 = big_mount_dx + height*16 - 8*j - stage.offset * 0.05
					
				spr(side_spr,x1,y)

				rectfill(x1+8,y,x2,y+8,1)
				for k=0,flr((height-j)/2) do
					local k = rnd_int(16*height-16*j-32)
					local s = rnd_int(5) == 1 and 86 or ((rnd_int(2) == 1) and 85 or 102)
					spr(s,x1+16+k,y,1,1,rnd_int(2)==1)
				end
					
				spr(side_spr,x2,y,1,1,true)		
			end
			
			spr(74,big_mount_dx + 8*(height - 1) - stage.offset * 0.05,k_mountain-height*8,3,2)
			
			
			big_mount_dx += height*16 + dist
		end
		
		rectfill(0,k_mountain,128,128,this.mountain_clr)
				
		-- draw mountains
		local mount_dx = 0
		for offset in all(this.mountains) do
			mount_dx += offset
			
			-- add parallax
			local x = mount_dx - stage.offset * 0.125
			local y = k_mountain
		
			spr(99, x, y - 8, 2, 1, true)
			spr(64, x + 16, y - 24, 4, 3)
			spr(100, x + 48, y - 8)
			mount_dx += 56
		end
		palt(12,false)
	end,
}

-- logo 

logo = {}

function logo:init()
	music(0)
	self.frame_cnt = 0

	self.show_controls = false
	self.controls_y = 0

	self.items = {"resume game", "new game", "controls"}
	self.can_resume = dget(0) != 0
	self.item_idx = self.can_resume and 1 or 2
end

function logo:press()
	sfx_land()

	if self.item_idx == 1 then
		-- resume game
		stage.stage = dget(0)
		stage.offset = 0
		stage.init(stage)
		game_started = true
	elseif self.item_idx == 2 then
		-- start game
		stage.stage = 1
		stage.offset = 0
		stage.init(stage)
		game_started = true
	elseif self.item_idx == 3 then
		-- controls
		self.show_controls = true
	end
end

function logo:update()
	stage.offset += 0.125
	self.frame_cnt = ((self.frame_cnt + 1/12)%12)

	if (self.show_controls and self.controls_y < 128) self.controls_y += 2
	if (not self.show_controls and self.controls_y > 0) self.controls_y -= 2

	local is_jump = btn(k_jump)	
	local lst_is_jump = self.lst_is_jump
	self.lst_is_jump = is_jump

	local is_use = btn(k_use)	
	local lst_is_use = self.lst_is_use
	self.lst_is_use = is_use

	-- turn off controls
	if self.show_controls and (is_jump or is_use) and not lst_is_jump and not lst_is_use then
		self.show_controls = false
		return
	end

	-- return past this point
	if (self.show_controls) return

	local is_up = btn(k_up)	
	local lst_is_up = self.lst_is_up
	self.lst_is_up = is_up

	local is_down = btn(k_down)	
	local lst_is_down = self.lst_is_down
	self.lst_is_down = is_down

	if is_down and not lst_is_down then
		self.item_idx = min(self.item_idx + 1, #self.items)
		sfx_jump()
	end
	if is_up and not lst_is_up then
		self.item_idx = max(self.item_idx - 1, self.can_resume and 1 or 2)
		sfx_jump()
	end

	if (is_jump or is_use) and not lst_is_jump and not lst_is_use then
		self:press()
	end
end

function logo:draw()
	palt(12,true)
		
	local sine = sin(self.frame_cnt / 12)
	sspr(56,0,48,24,20,16 + 3 * sine,96,48)

	rectfill(0, 128 - 2.5 * 8, 128, 128, 8)
	
	-- add text
	nine_patch(20, 74, 100, 106, msg_patch)

	text_shadow("a game about goats", 118, 7)
	
	local i = 1
	local x_offset = 32
	local y_offset = 83
	for item in all(self.items) do
		-- shadow
		print(item, 44, y_offset + 1, 1)
		print(item, 44, y_offset, (i == 1 and not self.can_resume) and 6 or 7)

		-- indicator
		if i == self.item_idx and frames < 30 then
			-- shadow
			print("➡️", 32, y_offset + 1, 1)
			print("➡️", 32, y_offset, 7)
		end

		y_offset += 9
		i += 1
	end

	-- ease in out
	local red_y_tmp = (self.controls_y / 128)
	local red_y = 120 - 120 * red_y_tmp * red_y_tmp
	rectfill(0, red_y + 8, 128, 128, 8)

	-- draw controls
	if red_y < 8 then
		text_shadow("❎/z controls", 16, 7)

		nine_patch(20, 32, 100, 72, msg_patch)

		text_shadow("z to jump", 40, 7)
		text_shadow("❎ to use objects", 49, 7)
		text_shadow("⬅️➡️ to move ", 58, 7)
		text_shadow("capture the flag!", 67, 7)

		text_shadow("made by mbullington", 96, 7)
		text_shadow("music by smellyfishstiks", 105, 7)
	end

	palt(12,false)
end
