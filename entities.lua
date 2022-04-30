-- entities

entities = {}

function entities:add(entity)
  add(self,entity)
  local flag = 1
  if (entity.hit == true) flag = k_solid
  collision_map:set(entity.x,entity.y,flag)
end

function entities:del(entity)
  collision_map:set(entity.x,entity.y,0)
  del(self,entity)
end

function create_crate(x0,y0)
	return {
		x = x0,
		y = y0,
  		hit = true,
		can_use = false,
		-- summoning sickness lol
		summoning = true,
		lst_is_use = false,
		update = function(this)
      		local wx,wy = tx(this.x,this.y)

			this.can_use = (not bino.enabled) and (not player.has_crate) and abs(wx - player.x) < 10 and abs(wy - player.y) <= 2 and player.on_ground and collision_map:get(this.x,this.y - 1) != k_solid
			
			local lst_is_use = this.lst_is_use
			local is_use = btn(k_use)
			
			this.lst_is_use = is_use
			
			if this.can_use and (not this.summoning) and is_use and not lst_is_use then
				player.has_crate = true
				player:set_spr()
				sfx_use()
				-- delete self
				entities:del(this)
			end
			
			if this.summoning then
				this.summoning = false
			end
		end,
		draw = function(this)
      local wx,wy = tx(this.x,this.y)
			local x = -stage.offset+wx
			local y = wy

			spr(54,x,y)
			if this.can_use then
				palt(12,true)
				local sine = sin(player.frame_cnt / 6)
				spr(38,-stage.offset+player.x,player.y-10-sine*2)
				palt(12,false)
			end
		end
	}
end

function create_flag(x0,y0)
	return {
		x = x0,
		y = y0,
		flag_y = 0,
		is_win = false,
		update = function(this)
			local wx,wy = tx(this.x,this.y)
			local is_win = abs(wx - player.x) < 10 and abs(wy - player.y) <= 2
			local lst_is_win = this.is_win
			this.is_win = is_win
			
			if (is_win and not lst_is_win) then
				stage:next()
			end
			
			if (is_win and this.flag_y < 16) this.flag_y += (1/3)
		end,
		draw = function(this)
   local wx,wy = tx(this.x,this.y)
			local x = -stage.offset+wx
			local y = wy
			
			local fo = 0
			if ((frames % 30) < 15) fo = 1

			palt(12,true)
			
			-- pole
			spr(52,x,y)
			spr(52,x,y-8)
			spr(52,x,y-16)
			-- top
			spr(56,x,y-24)
			spr(36,x,y-24+this.flag_y)
			spr(35,x-8,y-24+fo+this.flag_y)
			
			palt(12,false)
		end,
	}
end

function create_bino(x0,y0)
	return {
		x = x0,
  y = y0,
  can_use = false,
  lst_is_use = false,
  update = function(this)
      local wx,wy = tx(this.x,this.y)
      local lst_is_use = this.lst_is_use
      local is_use = btn(k_use)
      this.lst_is_use = is_use

  	this.can_use = (not bino.enabled) and (bino.margin < 8) and (not player.has_crate) and abs(wx - player.x) < 10 and abs(wy - player.y) <= 2 and player.on_ground
		
            if is_use and (not lst_is_use) and this.can_use then
                sfx_use()
                bino.enabled = true
            end
		end,
		draw = function(this)
  	local wx,wy = tx(this.x,this.y)
			local x = -stage.offset+wx
			local y = wy

			palt(12,true)
			spr(55,x,y)            
      if this.can_use then
				local sine = sin(player.frame_cnt / 6)
				spr(59,-stage.offset+player.x,player.y-10-sine*2,3,1)
      end
      palt(12,false)
	  end,
	}
end

-- particles

particles = {}

function init_particles()
	for i=0,12 do
		add(particles, {
			x = rnd(128),
			y = rnd(128),
			s = rnd_int(2) + 1,
			v = rnd(2)+0.05,
			wobble = rnd(1),
		})
	end
end

function update_particle(this)
	this.x += this.v
	this.y += sin(this.wobble)
	this.wobble += this.v/32

	srand(this.x + this.y)
	
	if this.x > 132 then
		this.x = -16
		this.y = rnd(128)
	end
end

function draw_particle(this)
	rectfill(this.x, this.y, this.x + this.s, this.y + this.s, 7)
end