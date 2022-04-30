-- collision map

collision_map = {}

function collision_map:init(x,y)
	self.x = x
	self.y = y

	local len = #self
	-- remove old
	for i=1,len do deli(self,1) end
	
	local newlen = x*y
	for i=0,newlen do add(self,0) end
end

function collision_map:get(i,j)
	local idx = i*self.y+j+1
	return self[idx]
end

function collision_map:set(i,j,flag)
	local idx = i*self.y+j+1
	self[idx] = flag
end

-- hitbox

function pip(x,y)
	if (y < 0) return false
	return collision_map:get(flr(x),flr(y)) == k_solid
end

function hit(x1,y1,x2,y2)
	if pip(untx(x1, y1)) then return 1 end
	if pip(untx(x1, y2)) then return 3 end
	if pip(untx(x2, y1)) then return 2 end
	if pip(untx(x2, y2)) then return 4 end
	return 0
end