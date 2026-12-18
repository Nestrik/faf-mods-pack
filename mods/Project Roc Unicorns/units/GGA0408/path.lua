-- Recheck moving domes on every pulse. All distances are in map units along the locked ground direction.
-- At depth d the cross-section is a disk of radius base+slope*d.
-- For a sphere use its radial distance to the axis in the transverse plane.
local function entry(along,side,r2,base,slope)
    if r2<0 then return end
    local radius=math.sqrt(r2)
    local front=along-radius
    if side<=base+slope*front then
        if front>=0 then return front end
        return along+radius
    end
    local gap=side-base
    local a=1+slope*slope
    local b=along+gap*slope
    local disc=b*b-a*(along*along+gap*gap-r2)
    if disc<0 then return end
    local d=(b-math.sqrt(disc))/a
    if d<0 then
        if side<=base+slope*(along+radius) then return along+radius end
        return (b+math.sqrt(disc))/a
    end
    return d
end
function Resolve(origin, dx, dz, range, width, enemies, terrain, startWidth, spent, rise)
    local limit, block = range, false
    local height = origin[2]
    -- Keep range in map units. Project domes onto the tilted axis in 3D.
    rise=rise or 0
    local scale=math.sqrt(1+rise*rise)
    -- Locate the first terrain crossing even for narrow ridges.
    local ground=false
    for sample=1,math.ceil(range*4) do
        local hi=math.min(range,sample*.25)
        if terrain(origin[1]+dx*hi,origin[3]+dz*hi)>height+rise*hi+.0001 then
            local lo=(sample-1)*.25
            for k=1,9 do
                local mid=(lo+hi)*.5
                if terrain(origin[1]+dx*mid,origin[3]+dz*mid)>height+rise*mid+.0001 then
                    hi=mid
                else
                    lo=mid
                end
            end
            limit=hi
            ground=true
            break
        end
    end
    local base = startWidth * .5
    local slope = (width-startWidth)*.5/range
    local victims = {}
    local count = 0
    for i=1,table.getn(enemies) do
        local u=enemies[i]
        local shield=u.MyShield
        if shield and not (spent and spent[shield]) and not shield:BeenDestroyed()
            and shield.ShieldType~='Personal' and shield:IsUp() and shield.Size and shield.Size>0 then
            local q=shield:GetPosition()
            local cx,cy,cz=q[1],q[2],q[3]
            -- Mobile domes are attached to the generator root with a vertical offset.
            -- Use its simulation position even if the child has not caught up yet.
            local hash=u.Blueprint.CategoriesHash
            if hash and hash.MOBILE and shield.ShieldVerticalOffset then
                local p=u:GetPosition()
                cx,cy,cz=p[1],p[2]+shield.ShieldVerticalOffset,p[3]
            end
            local x,z=cx-origin[1],cz-origin[3]
            local along=x*dx+z*dz
            local across=math.abs(x*dz-z*dx)
            local dy=cy-height
            local normal=(dy-along*rise)/scale
            local radial=math.sqrt(across*across+normal*normal)
            local d=entry((along+dy*rise)/scale,radial,shield.Size*shield.Size*.25,base,slope/scale)
            if d then d=d/scale end
            if d and d>=0 and d<=limit then limit=d;block=shield end
        end
        if not (spent and spent[u]) and not u.Dead and u.Layer=='Land' and not u:IsUnitState('Attached') then
            local p=u:GetPosition()
            local x,z=p[1]-origin[1],p[3]-origin[3]
            local along=x*dx+z*dz
            local across=math.abs(x*dz-z*dx)
            local bp=u.Blueprint
            local half=base+slope*along
            local extent=math.min(bp.SizeX or 0,bp.SizeZ or 0)*.5
            -- Closest point of the unit profile to the disk centre. Keep the
            -- existing horizontal extent and centre depth for damage ordering.
            local lateral=math.max(0,across-extent)
            local y=height+rise*along
            local vertical=math.max(0,p[2]-y,y-p[2]-(bp.SizeY or 0))/scale
            if along>=0 and along<=range and lateral*lateral+vertical*vertical<=half*half then
                count=count+1
                victims[count]={unit=u,d=along,p=p}
            end
        end
    end
    return limit,block,victims,ground and not block
end
