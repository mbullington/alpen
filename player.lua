-- player

player = {}

function player:init()
	self.spr_arr = {37,53}
	self.spr_crate_arr = {5,6}
	self:set_spr()
	
	self.vy = 0
	self.on_ground = true
	self.has_crate = false
	
	self.crate_x = -1
	self.crate_y = -1
	
	self.lst_input = 0
	self.lst_is_use = false
	self.frame_cnt = 0
end

function player:set_spr()
	if (self.has_crate) then
		self.spr = self.spr_crate_arr[rnd_int(2) + 1]
		return
	end
	self.spr = self.spr_arr[rnd_int(2) + 1]
end

function player:update()
	self.frame_cnt = ((self.frame_cnt + 1/12)%12)
	
	if (bino.enabled or stage.countdown > 0) return

	local input = btn(k_right) and 1 or (btn(k_left) and -1 or 0)
	local is_jump = btn(k_jump)
	local is_down = btn(k_down)
	local is_use = btn(k_use)
	
	local lst_is_use = self.lst_is_use
	self.lst_is_use = is_use
	
	local hitbox_x = 7
	local hitbox_y = 7
	
	local k_dx = 0.75
	local k_jump_dy = 1.4
	local k_gravity = 0.1

	-- control animation		
	if (input != 0) and (not is_down) then
		if ((frames % 5) == 0 or input != self.lst_input or btn(k_use)) then
		  self:set_spr()
		end
		
		self.lst_input = input
	end
	
	if (is_down and not self.has_crate and self.on_ground) then
		self.spr = 21
	end
	if self.spr == 21 and (not self.on_ground or not is_down) then
		self:set_spr()
	end
	
	if (self.on_ground and is_jump) then
		self.on_ground = false
		self.vy = k_jump_dy
		-- play sound
		sfx_jump()
	end
	
	-- check on ground
	if self.on_ground and hit(self.x,self.y,self.x + hitbox_x,self.y + hitbox_y + 1) == 0 then
		self.on_ground = false
	end
	-- gravity
	if not self.on_ground then
		self.vy -= k_gravity
	end
	
	local oldx = self.x
	local newx = max(self.x + input * k_dx, 0)
	local newy = self.y - self.vy

	local y_col = hit(self.x,newy,self.x + hitbox_x,newy + hitbox_y)
	-- double check the box.
	if self.has_crate and y_col == 0 then
		y_col = hit(self.x,newy - 8, self.x + hitbox_x, newy + hitbox_y - 8)
	end

	-- y collision
	if y_col == 0 then
		self.y = newy
	else
		self.on_ground = y_col >= 2
		self.vy = 0
		-- play sound
		if (y_col >= 2) sfx_land()
	end

	local x_col = hit(newx,self.y,newx + hitbox_x,self.y + hitbox_y)
	-- double check the box.
	if self.has_crate and x_col == 0 then
		x_col = hit(newx,self.y-8,newx + hitbox_x,self.y + hitbox_y-8)
	end
	
	-- x collision
	if x_col == 0 then
		-- clamp x to screen
		self.x = mid(newx, 0, stage.width * 8 - hitbox_x)
		
		local k_border = 45
		
		-- move camera if needed
		if abs(stage.offset - self.x) < k_border then
			stage.offset = max(stage.offset - abs(oldx - self.x), 0)
		end
		if abs(stage.offset + 128 - self.x) < k_border then
			stage.offset = min(stage.offset + abs(self.x - oldx), stage.width * 8 - 128)
		end
	end
	
	-- try to find a place for new crate
	local lst = self.lst_input
	if self.has_crate then
		local crate_x = 0
		if lst <= 0 then
			crate_x = flr(self.x/8)*8-8
		else
			crate_x = ceil((self.x+hitbox_x)/8)*8
		end
		local crate_y = self.y
		
		-- jumping mechanic
		if not self.on_ground and hit(crate_x,crate_y,crate_x+hitbox_x,crate_y+hitbox_y) == 0 then
			crate_x += lst*8
		end
		
		-- hit test for x pos
		if crate_x <= stage.width * 8 - hitbox_x and hit(crate_x,crate_y,crate_x+hitbox_x,crate_y+hitbox_y) == 0 then
			-- hit test for y so it 'falls'
			local i = 1
			while hit(crate_x,crate_y+i,crate_x+hitbox_x,crate_y+i+hitbox_y) == 0 do
				i += 1
			end
			crate_y += i - 1
			
			self.crate_x = crate_x
			self.crate_y = crate_y
		else
			self.crate_x = -1
			self.crate_y = -1
		end
	else
		self.crate_x = -1
		self.crate_y = -1
	end
	
	-- check to place
	if self.crate_x > -1 and is_use and not lst_is_use then
		self.has_crate = false
		sfx_drop()
		entities:add(create_crate(round(self.crate_x/8), ceil(self.crate_y/8)-9))
		self:set_spr()
	end
end

function player:draw()
	palt(12,true)
		
	local x = self.x - stage.offset
	local y = self.y

	spr(self.spr,x,y,1,1,self.lst_input == 1)
	palt(12,false)

	if self.has_crate then
		spr(54,x,y-8)
		if self.crate_x > -1 then
			palt(12,true)
			spr(22,self.crate_x - stage.offset,self.crate_y)
			palt(12,false)
		end
	end
end
