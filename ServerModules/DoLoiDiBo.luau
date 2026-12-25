-- DoLoiDiBo (ModuleScript, ServerStorage/ServerModules) — CÔNG CỤ DỰNG, chạy trong Studio lúc đang Play (Server) — bước 5.8 Phần 2 (#157)
-- Dò lối đi bộ trên vỉa hè Khu 1 cho người đi đường (Client/NguoiDiDuong). Chạy lúc Play để có đủ quán trà đá, tiệm sửa xe… do server dựng.
--   1) mỗi bên mỗi phố: cứ 4 studs dò các vệt đi trên mặt vỉa hè, bỏ chỗ vướng cột / biển / hàng quán / nhà, chọn vệt thẳng nhất;
--   2) nối góc phố (chỉ đi trên vỉa hè), nối qua miệng ngõ; 3) nối 2 vỉa hè ở vạch qua đường có đèn.
-- Dùng: thanh lệnh tab Server: print(require(game.ServerStorage.ServerModules.DoLoiDiBo).Do()) → chép kết quả qua
--   CongCu/BanDo/tao_loi_di_bo.py để sinh Shared/LoiDiBoKhu1. Sửa vỉa hè / dựng thêm đồ trên vỉa hè thì chạy lại.
-- Kết quả: N <x> <z> = nút · E <a> <b> <loai> <nutDen> <doan> <y> <x z ...> (loai 0 vỉa hè, 1 góc phố, 2 miệng ngõ, 3 vạch có đèn)
local M = {}

function M.Do(): string
	local S = game:GetService("ReplicatedStorage").Shared
	local B, V, TD, DN = require(S.BanDoKhu1), require(S.VachDungKhu1), require(S.TimDuong), require(S.DuongNPCKhu1)
	local K = workspace.Khu1
	local V2, V3 = Vector2.new, Vector3.new
	local R = 1.0 -- nửa bề ngang người

	-- ===== vật cản =====
	local O = 8
	local luoi = {}
	local soCan = 0
	local BO = { ViaHe = true, BoVia = true, Duong = true, NenLot = true, VachKeDuong = true, Ho = true }
	local function them(p)
		if not p:IsA("BasePart") or (p.Transparency >= 1 and not p.CanCollide) or p:IsA("Terrain") then return end
		local c, s = p.CFrame, p.Size
		if s.X > 250 or s.Z > 250 then return end
		local _, _, _, a, b, cc, d, e, f, g, h, i = c:GetComponents()
		local ex = (math.abs(a) * s.X + math.abs(b) * s.Y + math.abs(cc) * s.Z) / 2
		local ey = (math.abs(d) * s.X + math.abs(e) * s.Y + math.abs(f) * s.Z) / 2
		local ez = (math.abs(g) * s.X + math.abs(h) * s.Y + math.abs(i) * s.Z) / 2
		local q = c.Position
		if q.Y + ey < 4.45 or q.Y - ey > 9.3 then return end
		soCan += 1
		for x = math.floor((q.X - ex - R) / O), math.floor((q.X + ex + R) / O) do
			for z = math.floor((q.Z - ez - R) / O), math.floor((q.Z + ez + R) / O) do
				local k = x * 100000 + z
				local t = luoi[k]
				if not t then t = {} luoi[k] = t end
				t[#t + 1] = { c:Inverse(), s.X / 2 + R, s.Y / 2 + 0.3, s.Z / 2 + R }
			end
		end
	end
	local dem = 0
	local function duyet(goc)
		for _, c in goc:GetChildren() do
			dem += 1
			if dem % 20000 == 0 then task.wait() end
			if c:IsA("BasePart") then them(c) end
			if not c:FindFirstChildOfClass("Humanoid") then duyet(c) end
		end
	end
	for _, c in workspace:GetChildren() do
		if c == K then
			for _, f in K:GetChildren() do
				if not BO[f.Name] then duyet(f) end
			end
		elseif not c:IsA("Terrain") and not c:IsA("Camera") and c.Name ~= "XeDo" and c.Name ~= "SuCoGiaoThong" and not c.Name:find("CSGT") then
			if c:IsA("BasePart") then them(c) end
			if not c:FindFirstChildOfClass("Humanoid") then duyet(c) end
		end
	end
	local function vuong(x, z)
		local t = luoi[math.floor(x / O) * 100000 + math.floor(z / O)]
		if not t then return false end
		for _, o in t do
			for _, y in { 4.8, 6.5, 8.6 } do
				local p = o[1] * V3(x, y, z)
				if math.abs(p.X) < o[2] and math.abs(p.Y) < o[3] and math.abs(p.Z) < o[4] then return true end
			end
		end
		return false
	end

	-- ===== mặt đất =====
	local function thamSo(ds)
		local r = RaycastParams.new()
		r.FilterType = Enum.RaycastFilterType.Include
		r.FilterDescendantsInstances = ds
		return r
	end
	local pVH, pTat = thamSo({ K.ViaHe }), thamSo({ K.ViaHe, K.BoVia, K.Duong, K.NenLot })
	local function trenVH(x, z) return workspace:Raycast(V3(x, 6, z), V3(0, -3, 0), pVH) ~= nil end
	local function dat(x, z)
		local r = workspace:Raycast(V3(x, 6, z), V3(0, -4, 0), pTat)
		if r then return r.Instance.Name, r.Position.Y end
		return nil, 0
	end
	local OK_GOC = { ViaHe = true, BoVia = true }
	local OK_NGO = { ViaHe = true, BoVia = true, Ngo = true, DocNgo = true, DocNgoDem = true, NenLot = true, NenLotDa = true, NenLotNhua = true }
	local function doanOk(p, q, ok)
		local d = q - p
		local n = math.max(1, math.ceil(d.Magnitude))
		for i = 0, n do
			local r = p + d * (i / n)
			if not ok[dat(r.X, r.Y) or ""] or vuong(r.X, r.Y) then return false end
		end
		return true
	end

	-- ===== đường tâm phố =====
	local cong, congTL = {}, {}
	for i, dv in DN do
		local ds = {}
		for k = 1, #dv - 1, 2 do ds[#ds + 1] = V2(dv[k], dv[k + 1]) end
		local tl = { 0 }
		for k = 2, #ds do tl[k] = tl[k - 1] + (ds[k] - ds[k - 1]).Magnitude end
		cong[i], congTL[i] = ds, tl
	end
	local function duongTam(i) return cong[i] or TD.DiemDoan[i], congTL[i] or TD.TichLuyDoan[i] end
	local function tai(ds, tl, s)
		for k = 1, #ds - 1 do
			if s <= tl[k + 1] or k == #ds - 1 then
				local h = (ds[k + 1] - ds[k]).Unit
				return ds[k] + h * (s - tl[k]), h
			end
		end
	end

	-- ===== 1) vệt đi trên từng bên phố =====
	local function rdp(ds, tol)
		if #ds < 3 then return ds end
		local a, b = ds[1], ds[#ds]
		local ab = b - a
		local L = ab.Magnitude
		local m, km = -1, 0
		for i = 2, #ds - 1 do
			local r = ds[i] - a
			local kc = if L > 0 then math.abs(ab.X * r.Y - ab.Y * r.X) / L else r.Magnitude
			if kc > m then m, km = kc, i end
		end
		if m <= tol then return { a, b } end
		local t, u = {}, {}
		for i = 1, km do t[i] = ds[i] end
		for i = km, #ds do u[#u + 1] = ds[i] end
		local x, y = rdp(t, tol), rdp(u, tol)
		for i = 2, #y do x[#x + 1] = y[i] end
		return x
	end
	local BUOC, COT = 4, 0.7
	local tuyen = {} -- { ds, doan, ben, nutDau, nutCuoi }
	for i, d in B.doan do
		local vh = d[8] or 0
		if vh < 4 then continue end
		task.wait()
		local ds, tl = duongTam(i)
		local L = tl[#tl]
		local nk = math.floor((vh - 2.4) / COT) + 1
		for _, ben in { 1, -1 } do
			local hang = {} -- [cot][k] = điểm
			local n = math.floor(L / BUOC)
			for c = 0, n do
				local p, h = tai(ds, tl, math.min(c * BUOC, L))
				local phai = V2(-h.Y, h.X) * ben
				hang[c] = {}
				for k = 1, nk do
					local q = p + phai * ((d[7] or 20) / 2 + 1.8 + (k - 1) * COT)
					if trenVH(q.X, q.Y) and trenVH(q.X + phai.X * 0.6, q.Y + phai.Y * 0.6) and not vuong(q.X, q.Y) then hang[c][k] = q end
				end
			end
			local tuyenBen = {}
			local c = 0
			while c <= n do
				if next(hang[c]) == nil then c += 1 continue end
				-- quy hoạch động từ cột c tới khi đứt
				local gia, tu = { [c] = {} }, {}
				for k in hang[c] do gia[c][k] = math.abs(k - nk / 2) * 0.1 end
				local e = c
				while e < n do
					local g, t, co = {}, {}, false
					for k, q in hang[e + 1] do
						for k0, g0 in gia[e] do
							local lech = math.abs(k - k0)
							if lech <= 3 and (q - hang[e][k0]).Magnitude < BUOC * 2.2 then
								local v = g0 + lech * 1.2 + math.abs(k - nk / 2) * 0.1
								if not g[k] or v < g[k] then g[k], t[k], co = v, k0, true end
							end
						end
					end
					if not co then break end
					e += 1
					gia[e], tu[e] = g, t
				end
				local kt, gt = nil, math.huge
				for k, g in gia[e] do if g < gt then kt, gt = k, g end end
				local m, k = {}, kt
				for j = e, c, -1 do
					table.insert(m, 1, hang[j][k])
					if j > c then k = tu[j][k] end
				end
				if e - c >= 5 then
					table.insert(tuyenBen, { ds = m, doan = i, ben = ben })
				end
				c = e + 1
			end
			if #tuyenBen > 0 then
				tuyenBen[1].dauNut = d[1]
				tuyenBen[#tuyenBen].cuoiNut = d[2]
				for j, t in tuyenBen do
					t.sau = tuyenBen[j + 1]
					t.ds = rdp(t.ds, 0.3)
					table.insert(tuyen, t)
				end
			end
		end
	end

	-- ===== 2) nối góc phố + miệng ngõ =====
	local noi = {} -- { p, q, giua?, loai, nut, doan }
	local function thuNoi(p, q, ok, loai)
		if doanOk(p, q, ok) then
			table.insert(noi, { p = p, q = q, loai = loai })
			return true
		end
		local tam = (p + q) / 2
		local tot, dt = nil, math.huge
		for x = -14, 14, 2 do
			for z = -14, 14, 2 do
				local g = tam + V2(x, z)
				local l = (g - p).Magnitude + (q - g).Magnitude
				if l < dt and l < (q - p).Magnitude * 1.7 + 6 and trenVH(g.X, g.Y) and doanOk(p, g, ok) and doanOk(g, q, ok) then
					tot, dt = g, l
				end
			end
		end
		if tot then
			table.insert(noi, { p = p, q = q, giua = tot, loai = loai })
			return true
		end
		return false
	end
	local soGoc, soNgo = 0, 0
	local dauCuaNut = {}
	for _, t in tuyen do
		if t.sau then
			local p, q = t.ds[#t.ds], t.sau.ds[1]
			if (q - p).Magnitude < 34 and thuNoi(p, q, OK_NGO, 2) then soNgo += 1 end
		end
		for _, e in { { t.dauNut, t.ds[1] }, { t.cuoiNut, t.ds[#t.ds] } } do
			if e[1] then
				dauCuaNut[e[1]] = dauCuaNut[e[1]] or {}
				table.insert(dauCuaNut[e[1]], { t = t, p = e[2] })
			end
		end
	end
	for _, ds in dauCuaNut do
		task.wait()
		local cap = {}
		for i = 1, #ds do
			for j = i + 1, #ds do
				local kc = (ds[i].p - ds[j].p).Magnitude
				if ds[i].t ~= ds[j].t and kc < 60 then table.insert(cap, { i, j, kc }) end
			end
		end
		table.sort(cap, function(a, b) return a[3] < b[3] end)
		local dung = {}
		for _, c in cap do
			if not dung[c[1]] and not dung[c[2]] then
				if c[3] < 0.5 or thuNoi(ds[c[1]].p, ds[c[2]].p, OK_GOC, 1) then
					dung[c[1]], dung[c[2]] = true, true
					soGoc += 1
				elseif c[3] < 34 and thuNoi(ds[c[1]].p, ds[c[2]].p, OK_NGO, 2) then
					dung[c[1]], dung[c[2]] = true, true
					soNgo += 1
				end
			end
		end
	end

	-- ===== 3) vạch qua đường có đèn =====
	local cat = {} -- [tuyen] = { { k, t, p } }
	local function gan(p, xa)
		local tot, dt = nil, xa
		for _, t in tuyen do
			for k = 1, #t.ds - 1 do
				local a, b = t.ds[k], t.ds[k + 1]
				local ab = b - a
				local u = math.clamp((p - a):Dot(ab) / math.max(ab:Dot(ab), 1e-6), 0, 1)
				local q = a + ab * u
				local kc = (p - q).Magnitude
				if kc < dt then tot, dt = { t = t, k = k, u = u, p = q }, kc end
			end
		end
		return tot
	end
	local soVach, soVachHong = 0, 0
	for nut, ds in V.dung do
		local pn = V2(B.nut[nut][1], B.nut[nut][2])
		for doan, vach in ds do
			task.wait()
			local d = B.doan[doan]
			local dt, tl = duongTam(doan)
			local L = tl[#tl]
			local p0, h = tai(dt, tl, if d[1] == nut then math.min(vach, L) else math.max(L - vach, 0))
			local ra = if d[1] == nut then h else -h
			local phai = V2(-ra.Y, ra.X)
			local tong, n = 0, 0
			for _, v in K.VachKeDuong:GetChildren() do
				if v.Name == "VachQuaDuong" then
					local r = V2(v.Position.X, v.Position.Z) - p0
					local doc, ngang = r:Dot(ra), r:Dot(phai)
					local tr = v.CFrame.RightVector
					if doc > -19 and doc < 1 and math.abs(ngang) < d[7] / 2 + 2 and math.abs(tr.X * ra.X + tr.Z * ra.Y) > 0.9 then
						tong += doc
						n += 1
					end
				end
			end
			if n < 3 then soVachHong += 1 continue end
			local tam = p0 + ra * (tong / n)
			local dau = {}
			for _, ben in { 1, -1 } do
				for w = d[7] / 2 - 3, d[7] / 2 + 16, 0.5 do
					local q = tam + phai * (ben * w)
					if trenVH(q.X, q.Y) and trenVH(q.X - phai.X * ben * 0.8, q.Y - phai.Y * ben * 0.8) and not vuong(q.X, q.Y) then
						dau[ben] = q
						break
					end
				end
			end
			if not (dau[1] and dau[-1]) then soVachHong += 1 continue end
			local g1, g2 = gan(dau[1], 16), gan(dau[-1], 16)
			if not (g1 and g2) or g1.t == g2.t then soVachHong += 1 continue end
			for _, g in { { g1, dau[1] }, { g2, dau[-1] } } do
				cat[g[1].t] = cat[g[1].t] or {}
				table.insert(cat[g[1].t], g[1])
				if (g[1].p - g[2]).Magnitude > 0.3 then
					table.insert(noi, { p = g[1].p, q = g[2], loai = 1 })
				end
			end
			table.insert(noi, { p = dau[1], q = dau[-1], loai = 3, nut = nut, doan = doan })
			soVach += 1
		end
	end

	-- ===== xuất =====
	local nutSo, dsNut, ra = {}, {}, {}
	local function soNut(p)
		local k = string.format("%.1f %.1f", p.X, p.Y)
		if not nutSo[k] then
			dsNut[#dsNut + 1] = k
			nutSo[k] = #dsNut
		end
		return nutSo[k]
	end
	local tongDai = 0
	local function xuat(ds, loai, nut, doan)
		local a, b = soNut(ds[1]), soNut(ds[#ds])
		if a == b then return end
		local t = {}
		for i = 2, #ds - 1 do t[#t + 1] = string.format("%.1f %.1f", ds[i].X, ds[i].Y) end
		for i = 2, #ds do tongDai += (ds[i] - ds[i - 1]).Magnitude end
		local y = 4.05
		if loai >= 2 then
			local g = (ds[1] + ds[#ds]) / 2
			local _, yy = dat(g.X, g.Y)
			if yy > 3 then y = yy end
		end
		ra[#ra + 1] = string.format("E %d %d %d %d %d %.2f %s", a, b, loai, nut or 0, doan or 0, y, table.concat(t, " "))
	end
	for _, t in tuyen do
		local cs = cat[t]
		if not cs then
			xuat(t.ds, 0)
		else
			table.sort(cs, function(a, b) return a.k + a.u < b.k + b.u end)
			local ht, k0 = { t.ds[1] }, 1
			for _, c in cs do
				for k = k0 + 1, c.k do ht[#ht + 1] = t.ds[k] end
				k0 = math.max(k0, c.k)
				if (ht[#ht] - c.p).Magnitude > 0.05 then ht[#ht + 1] = c.p end
				if #ht > 1 then xuat(ht, 0) end
				ht = { c.p }
			end
			for k = k0 + 1, #t.ds do
				if (ht[#ht] - t.ds[k]).Magnitude > 0.05 then ht[#ht + 1] = t.ds[k] end
			end
			if #ht > 1 then xuat(ht, 0) end
		end
	end
	for _, n in noi do
		xuat(if n.giua then { n.p, n.giua, n.q } else { n.p, n.q }, n.loai, n.nut, n.doan)
	end
	local kq = { string.format("TOM can=%d tuyen=%d goc=%d ngo=%d vach=%d hong=%d nut=%d canh=%d dai=%.0f", soCan, #tuyen, soGoc, soNgo, soVach, soVachHong, #dsNut, #ra, tongDai) }
	for _, k in dsNut do kq[#kq + 1] = "N " .. k end
	for _, e in ra do kq[#kq + 1] = e end
	return table.concat(kq, "\n")
end

return M
