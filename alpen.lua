-- alpen
-- michael bullington

frames = 0
game_started = false

-- constants

k_left = 0
k_right = 1
k_up = 2
k_down = 3
k_jump = 4
k_use = 5

k_solid = 2

-- stage

stage = {
	stage = 1,
	countdown = 0,
	offset = 0,
	init = function(this)
		dset(0, this.stage)

		-- remove all entities
		local len = #entities
		for i=0,len do deli(entities,1) end
		
		this.offset = 0
		this.bino_offset = 0
		this.count_dst = -1

		this.celx = stages[this.stage].celx
		this.cely = stages[this.stage].cely
		this.width = stages[this.stage].width
		this.height = stages[this.stage].height
		
		collision_map:init(this.width,this.height)
		
		-- loop through map tiles
		for i=0,this.width-1 do
			for j=0,this.height-1 do
				local n = mget(this.celx+i,this.cely+j)
				local remove = false
				-- solid
				if (fget(n) & 0x80 > 0) then
					collision_map:set(i,j,k_solid)
				end
				
				-- player position
				if n == 53 then
					player.x = i*8
					player.y = 128-this.height*8+j*8
					remove = true
				-- add crate
				elseif n == 54 then
					entities:add(create_crate(i,j))
					remove = true
				-- add bino
				elseif n == 55 then
					entities:add(create_bino(i,j))
					remove = true
				-- add flag
				elseif n == 36 then
					entities:add(create_flag(i,j))
					remove = true
				end
				
				if not remove then
					-- set second bit
					fset(n,6,true)
				end
			end
		end
	end,
	update = function(this)
		if (this.countdown > 0) this.countdown -= 1
		-- move to next stage
		if (this.countdown == k_slide) then
			this.stage = this.count_dst
			this.init(this)
			player:init()
		end
	
		if (bino.enabled and this.bino_offset > -16) then
			this.bino_offset -= (1/2)
		end
		if (not bino.enabled) and this.bino_offset < 0 then
			this.bino_offset += (1/2)
		end
	end,
	draw = function(this)
	 -- make sure black is alpha again
	 palt(0, true)
	 
	 local k = (this.offset / 8.0)
	 local tile = flr(k)
	 local draw_offset = k - tile
		palt(12,true)
		map(this.celx + tile, this.cely, -draw_offset * 8.0, 64, 17, 8, 0x40)
		palt(12,false)

		nine_patch(40,0+this.bino_offset,80,8+this.bino_offset,stage_patch)
		text_shadow("stage "..tostr(this.stage), 5+this.bino_offset, 7)
		
		palt(0, false)
	end
}

k_ct = 200
k_slide = 45

function stage:next()
	self.count_dst = self.stage + 1
	self.countdown = k_ct
end

function stage:restart()
	self.count_dst = self.stage
	self.countdown = k_ct
end

function stage:draw2()
	if self.countdown > k_slide then
		local x = player.x - self.offset
		local y = player.y
		
		local c = ((self.countdown+40)/k_ct)
		-- ease
		c=c*c

		palt(0,false)
		circfill(x,y,181-181*c,0)
		palt(0,true)
	elseif self.countdown > 0 then
		local c = 1-self.countdown/k_slide
		
		palt(0, false)
		rectfill(0,-128*c,128,-128*c+128,0)
	end
end

bino = {
	enabled = false,
	lst_enabled = false,
	og_offset = 0,
	margin = 0,
	lst_is_use = false,
	init = function(this)
	end,
	update = function(this)
		if (this.enabled and this.margin < 10) then
			this.margin += (1/3)
		end
		if ((not this.enabled) and this.margin > 0) then
			this.margin -= (1/3)
		end
		
		local lst_enabled = this.lst_enabled
		this.lst_enabled = this.enabled
		
		if this.enabled and not lst_enabled then
			this.og_offset = stage.offset
		end
				
		local lst_is_use = this.lst_is_use
  local is_use = btn(k_use)
  this.lst_is_use = is_use
  
  if is_use and (not lst_is_use) then
			sfx_drop()
			this.enabled = false
		end  
		
		if (not this.enabled) then
			if (lst_enabled) stage.offset = this.og_offset
			return
		end
		
		local input = btn(k_right) and 1 or (btn(k_left) and -1 or 0)
		stage.offset = mid(stage.offset + input, 0, stage.width * 8 - 128)
	end,
	draw = function(this)
		palt(0,false)
		local margin = this.margin
		
		rectfill(0,0,128,margin,0)
		rectfill(0,128-margin,128,128,0)
		if margin > 9 then
			print("binoculars",44,2,7)
			print("❎ to exit, ⬅️➡️ to seek",14,122,7)
		end
		
		palt(0,true)
	end
}

-- p8 functions

function _init()
	-- set up cart data
	cartdata("alpen_cart_data_1")

	bg.init(bg)
	logo:init()
	
	-- the actual game
	bino.init(bino)
	player:init()
	init_particles()
	
	menuitem(1, "restart stage", function() stage:restart() end)
end

function _update60()
	frames=((frames+1)%60)

	bg.update(bg)
	
	for particle in all(particles) do
		update_particle(particle)
	end
	
	if not game_started then
		logo:update()
		return
	end

	stage.update(stage)
	bino.update(bino)
	player:update()
	
	for entity in all(entities) do
		entity.update(entity)
	end
end

function _draw()
	-- clear screen
	cls()
	-- secret colors!
	pal(2,141,1)
	pal(9,129,1)
	
	rectfill(0,0,128,128,0)
	
	-- ordering is v important
	bg.draw(bg)
	
	if not game_started then
		logo:draw()
	else
		stage.draw(stage)
		player:draw()
		for entity in all(entities) do
			entity.draw(entity)
		end
	end
	
	for particle in all(particles) do
		draw_particle(particle)
	end
	
	bino.draw(bino)
	stage:draw2()
end