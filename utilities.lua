-- utilities

-- math

function rnd_int(mx)
	return flr(rnd(mx))
end

function round(n)
 if (n % 1) >= 0.5 then
 	return ceil(n)
 end
 return flr(n)
end

function tx(x,y)
  return x*8,y*8+64
end

function untx(x,y)
  return x/8,(y-64)/8
end

-- text

function center_text(text,y,c)
	local x = 64 - #text*2
	print(text,x,y,c)
end

function text_shadow(text,y,c)
	center_text(text,y+1,1)
	center_text(text,y,c)
end

-- nine patch
msg_patch = {
	13, 14, 15,
	45, 47, 46,
	29, 30, 31
}
stage_patch = {103,104,105,103,104,105,119,120,121}

function nine_patch(x1,y1,x2,y2,patch)
	for i=x1,x2,8 do
	 local top = i == x1 and patch[1] or (i == x2 and patch[3] or patch[2])
	 local middle = i == x1 and patch[4] or (i == x2 and patch[6] or patch[5])
	 local bottom = i == x1 and patch[7] or (i == x2 and patch[9] or patch[8])
	 
	 spr(top,i,y1)
	 if y1 + 8 <= y2 - 8 then
	 	for j=y1+8,y2-8,8 do
	 		spr(middle,i,j)
	 	end
	 end
		spr(bottom,i,y2)
	end
end

-- sounds

function sfx_jump()
	sfx(0, -1, 0, 18)
end

function sfx_land()
	sfx(0, -1, 18, 6)
end

function sfx_use()
	sfx(0, -1, 24, 4)
end

function sfx_drop()
	sfx(0, -1, 28)
end