-- ============================================
-- EggLab | Menu Compacto + Dividido (v11 - Posição da Print)
-- ============================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

local teleportando = false
local voandoBase = false
local andarAlturaAtivo = false
local antiRagdollAtivo = true
local antiConn = nil
local alturaConn = nil
local alturaY = 0

-- ============================================
-- FUNÇÃO CRIAR JANELA COMPACTA
-- ============================================
local function criarJanela(parentGui, nome, titulo, posicao)
    local frame = Instance.new("Frame")
    frame.Name = nome
    frame.Size = UDim2.new(0, 145, 0, 30)
    frame.Position = posicao
    frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    frame.BackgroundTransparency = 0.08
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Draggable = true
    frame.Parent = parentGui

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = frame

    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 26)
    header.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    header.BorderSizePixel = 0
    header.Parent = frame

    local hc = Instance.new("UICorner")
    hc.CornerRadius = UDim.new(0, 8)
    hc.Parent = header

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -26, 1, 0)
    title.Position = UDim2.new(0, 6, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = titulo
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.TextSize = 10
    title.Font = Enum.Font.GothamBold
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = header

    local btnToggle = Instance.new("TextButton")
    btnToggle.Name = "ToggleBtn"
    btnToggle.Size = UDim2.new(0, 20, 0, 20)
    btnToggle.Position = UDim2.new(1, -23, 0, 3)
    btnToggle.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    btnToggle.Text = "−"
    btnToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
    btnToggle.TextSize = 13
    btnToggle.Font = Enum.Font.GothamBold
    btnToggle.Parent = header

    local tc = Instance.new("UICorner")
    tc.CornerRadius = UDim.new(0, 4)
    tc.Parent = btnToggle

    local body = Instance.new("ScrollingFrame")
    body.Name = "Body"
    body.Size = UDim2.new(1, -8, 0, 0)
    body.Position = UDim2.new(0, 4, 0, 30)
    body.BackgroundTransparency = 1
    body.BorderSizePixel = 0
    body.ScrollBarThickness = 2
    body.CanvasSize = UDim2.new(0, 0, 0, 0)
    body.Parent = frame

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 4)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = body

    return frame, body, btnToggle
end

local function criarBotao(parentBody, texto, cor, ordem, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 24)
    btn.BackgroundColor3 = cor
    btn.Text = texto
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 10
    btn.Font = Enum.Font.Gotham
    btn.LayoutOrder = ordem
    btn.AutoButtonColor = true
    btn.Parent = parentBody

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 5)
    c.Parent = btn

    btn.MouseButton1Click:Connect(callback)
    return btn
end

local function ajustarJanela(frame, body, quantidadeItens)
    local alturaBody = quantidadeItens * 28 + 8
    body.Size = UDim2.new(1, -8, 0, alturaBody)
    body.CanvasSize = UDim2.new(0, 0, 0, alturaBody)
    frame.Size = UDim2.new(0, 145, 0, 30 + alturaBody + 6)
end

-- ============================================
-- CRIAR GUI
-- ============================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "EggLabMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = player:WaitForChild("PlayerGui")

-- ============================================
-- BUSCA BASE
-- ============================================
local function ignorarObjeto(obj)
    local n = (obj.Name or ""):lower()
    local p = (obj.Parent and obj.Parent.Name or ""):lower()
    if n:find("placa") or n:find("sign") or n:find("text") or n:find("billboard")
       or n:find("gui") or n:find("label") or n:find("letreiro") or n:find("quadro")
       or p:find("billboardgui") or p:find("surfacegui") then
        return true
    end
    return false
end

local function acharMinhaBase()
    local meuNome = player.Name:lower()
    local display = player.DisplayName:lower()
    local candChao, candPrincipal, candGenerico = nil, nil, nil

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") and not ignorarObjeto(obj) then
            local n = obj.Name:lower()
            local model = obj:FindFirstAncestorOfClass("Model")
            local mn = model and model.Name:lower() or ""

            local ehMeu = n:find(meuNome, 1, true)
                or (display ~= "" and n:find(display, 1, true))
                or mn:find(meuNome, 1, true)
                or (display ~= "" and mn:find(display, 1, true))

            local ehChao = n:find("floor") or n:find("chao") or n:find("chão")
                or n:find("base") or n:find("centro") or n:find("piso") or n:find("ground")

            if ehMeu then
                if ehChao then candChao = candChao or obj
                else candPrincipal = candPrincipal or obj end
            end

            if not candGenerico and ehChao
               and (n:find("laborat") or n:find("lab") or mn:find("laborat") or mn:find("lab")) then
                candGenerico = obj
            end
        end
    end

    return candChao or candPrincipal or candGenerico
end

-- ============================================
-- SOLTAR PET
-- ============================================
local function soltarPet(char, hum)
    pcall(function() hum:UnequipTools() end)
    for _, obj in ipairs(char:GetDescendants()) do
        if obj:IsA("WeldConstraint") or obj:IsA("Weld") or obj:IsA("ManualWeld") then
            local nomePai = (obj.Parent and obj.Parent.Name or ""):lower()
            if nomePai:find("hand") or nomePai:find("arm") or nomePai:find("tool")
               or obj.Name:lower():find("grip") then
                pcall(function() obj:Destroy() end)
            end
        end
    end
end

-- ============================================
-- TELEPORTE
-- ============================================
local function teleportar(posAlvo)
    if teleportando then return end
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end

    teleportando = true
    soltarPet(char, hum)
    local oldPlatform = hum.PlatformStand
    local oldSpeed = hum.WalkSpeed

    hum.PlatformStand = true
    hum.WalkSpeed = 0
    hum:ChangeState(Enum.HumanoidStateType.Physics)
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero

    local t = 0
    local conn
    conn = RunService.RenderStepped:Connect(function(dt)
        t = t + dt
        if t >= 0.6 or not hrp.Parent then
            conn:Disconnect()
            if hum and hum.Parent then
                hum.PlatformStand = oldPlatform
                hum.WalkSpeed = oldSpeed
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
                hum:ChangeState(Enum.HumanoidStateType.Running)
            end
            teleportando = false
            return
        end
        hrp.CFrame = CFrame.new(posAlvo)
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end)
end

local function tpRelativo(dy)
    local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    teleportar(hrp.Position + Vector3.new(0, dy, 0))
end

-- ============================================
-- ANDAR NA ALTURA
-- ============================================
local alturaBtn, descerBtn

local function pararAndarAltura()
    andarAlturaAtivo = false
    if alturaConn then alturaConn:Disconnect(); alturaConn = nil end

    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.PlatformStand = false
        hum.WalkSpeed = 16
        hum:ChangeState(Enum.HumanoidStateType.Running)
    end

    if alturaBtn then
        alturaBtn.Text = "🪂 Andar na Altura: OFF"
        alturaBtn.BackgroundColor3 = Color3.fromRGB(60, 90, 150)
    end
end

local function iniciarAndarAltura()
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end

    andarAlturaAtivo = true
    soltarPet(char, hum)

    alturaY = hrp.Position.Y + 45
    hum.PlatformStand = false
    hum.WalkSpeed = 32
    hum:ChangeState(Enum.HumanoidStateType.Running)

    alturaBtn.Text = "🪂 Andar na Altura: ON"
    alturaBtn.BackgroundColor3 = Color3.fromRGB(40, 160, 100)

    alturaConn = RunService.RenderStepped:Connect(function()
        if not andarAlturaAtivo or not hrp.Parent or not hum.Parent then
            pararAndarAltura()
            return
        end

        soltarPet(char, hum)

        local pos = hrp.Position
        local novaPos = Vector3.new(pos.X, alturaY, pos.Z)
        hrp.CFrame = CFrame.new(novaPos) * (hrp.CFrame - hrp.Position)

        local vel = hrp.AssemblyLinearVelocity
        hrp.AssemblyLinearVelocity = Vector3.new(vel.X, 0, vel.Z)
        hrp.AssemblyAngularVelocity = Vector3.zero
    end)
end

-- ============================================
-- VOAR ATÉ BASE
-- ============================================
local baseBtn

local function voarAteBase()
    if voandoBase or teleportando then return end
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end

    baseBtn.Text = "🔎 Procurando..."
    local basePart = acharMinhaBase()

    if not basePart then
        baseBtn.Text = "❌ Não encontrada!"
        task.wait(1.5)
        baseBtn.Text = "🏠 Voar até a Base"
        return
    end

    baseBtn.Text = "🏠 Voando..."
    voandoBase = true
    soltarPet(char, hum)

    local alvo = basePart.Position + Vector3.new(0, 3, 0)
    local model = basePart:FindFirstAncestorOfClass("Model")
    if model then
        local chao = model:FindFirstChild("Floor", true)
            or model:FindFirstChild("Chao", true)
            or model:FindFirstChild("Piso", true)
            or model:FindFirstChild("Base", true)
        if chao and chao:IsA("BasePart") then
            alvo = chao.Position + Vector3.new(0, 3, 0)
        end
    end

    local inicio = hrp.Position
    local alturaVoo = math.max(inicio.Y, alvo.Y) + 25

    hum.PlatformStand = true
    hum.WalkSpeed = 0
    hum:ChangeState(Enum.HumanoidStateType.Physics)

    local duracaoFase1 = 0.35
    local t = 0
    local fase = 1
    local posFase1 = Vector3.new(inicio.X, alturaVoo, inicio.Z)
    local posFase2Inicio = nil
    local conn

    conn = RunService.RenderStepped:Connect(function(dt)
        if not voandoBase or not hrp.Parent or not hum.Parent then
            conn:Disconnect()
            voandoBase = false
            baseBtn.Text = "🏠 Voar até a Base"
            if hum and hum.Parent then
                hum.PlatformStand = false
                hum.WalkSpeed = 16
                hum:ChangeState(Enum.HumanoidStateType.Running)
            end
            return
        end

        soltarPet(char, hum)
        hum.PlatformStand = true
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero

        t = t + dt

        if fase == 1 then
            local alpha = math.min(t / duracaoFase1, 1)
            hrp.CFrame = CFrame.new(inicio:Lerp(posFase1, alpha))
            if alpha >= 1 then
                fase = 2
                t = 0
                posFase2Inicio = posFase1
            end
        elseif fase == 2 then
            local dist = (alvo - posFase2Inicio).Magnitude
            local dur = math.clamp(dist / 150, 0.4, 3.0)
            local alpha = math.min(t / dur, 1)
            hrp.CFrame = CFrame.new(posFase2Inicio:Lerp(alvo, alpha))
            if alpha >= 1 then
                conn:Disconnect()
                voandoBase = false
                baseBtn.Text = "🏠 Voar até a Base"
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
                hum.PlatformStand = false
                hum.WalkSpeed = 16
                hum:ChangeState(Enum.HumanoidStateType.Running)
            end
        end
    end)
end

-- ============================================
-- ANTI-RAGDOLL
-- ============================================
local function aplicarAntiRagdoll(char)
    if antiConn then antiConn:Disconnect(); antiConn = nil end
    if not antiRagdollAtivo or not char then return end

    local hum = char:WaitForChild("Humanoid", 5)
    local hrp = char:WaitForChild("HumanoidRootPart", 5)
    if not hum or not hrp then return end

    hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
    hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
    hum:SetStateEnabled(Enum.HumanoidStateType.Physics, false)

    antiConn = RunService.RenderStepped:Connect(function()
        if not antiRagdollAtivo or not hum.Parent or not hrp.Parent then return end
        if teleportando or voandoBase or andarAlturaAtivo then return end

        if hum.PlatformStand or hum.Sit then
            hum.PlatformStand = false
            hum.Sit = false
        end

        local st = hum:GetState()
        if st == Enum.HumanoidStateType.FallingDown
        or st == Enum.HumanoidStateType.Ragdoll
        or st == Enum.HumanoidStateType.Physics then
            hum:ChangeState(Enum.HumanoidStateType.Running)
        end

        hrp.AssemblyAngularVelocity = Vector3.zero

        local look = hrp.CFrame.LookVector
        local flat = Vector3.new(look.X, 0, look.Z)
        if flat.Magnitude > 0.01 then
            hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + flat.Unit)
        end
    end)
end

local function removerAntiRagdoll()
    if antiConn then antiConn:Disconnect(); antiConn = nil end
    local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
        hum:SetStateEnabled(Enum.HumanoidStateType.Physics, true)
        hum.PlatformStand = false
        hum:ChangeState(Enum.HumanoidStateType.Running)
    end
end

if player.Character then aplicarAntiRagdoll(player.Character) end
player.CharacterAdded:Connect(function(char)
    task.wait(0.3)
    if antiRagdollAtivo then aplicarAntiRagdoll(char) end
end)

-- ============================================
-- POSIÇÃO IGUAL À PRINT (canto direito / topo)
-- ============================================
-- Na print: "Extras" fica à esquerda de "TP Andares", ambos no topo direito.
-- Vamos usar UDim2 com âncora no lado direito (1, 0) para ficar igual em qualquer tela.
local Janela1, Body1, Toggle1 = criarJanela(ScreenGui, "Janela1", "⚡ TP Andares", UDim2.new(1, -160, 0, 12))
local Janela2, Body2, Toggle2 = criarJanela(ScreenGui, "Janela2", "⚡ Extras",     UDim2.new(1, -315, 0, 12))

-- Controle abrir/fechar
local aberto1 = true
Toggle1.MouseButton1Click:Connect(function()
    aberto1 = not aberto1
    Body1.Visible = aberto1
    Janela1.Size = aberto1 and UDim2.new(0, 145, 0, 30 + Body1.Size.Y.Offset + 6) or UDim2.new(0, 145, 0, 30)
    Toggle1.Text = aberto1 and "−" or "+"
end)

local aberto2 = true
Toggle2.MouseButton1Click:Connect(function()
    aberto2 = not aberto2
    Body2.Visible = aberto2
    Janela2.Size = aberto2 and UDim2.new(0, 145, 0, 30 + Body2.Size.Y.Offset + 6) or UDim2.new(0, 145, 0, 30)
    Toggle2.Text = aberto2 and "−" or "+"
end)

-- ============================================
-- POPULAR JANELA 1 (TP + Altura)
-- ============================================
criarBotao(Body1, "⬆️ +10 (1 andar)",  Color3.fromRGB(150, 60, 60), 1, function() tpRelativo(10)  end)
criarBotao(Body1, "⬆️ +20 (2 andares)", Color3.fromRGB(150, 60, 60), 2, function() tpRelativo(20)  end)
criarBotao(Body1, "⬆️ +50",             Color3.fromRGB(150, 60, 60), 3, function() tpRelativo(50)  end)
criarBotao(Body1, "⬆️ +100",            Color3.fromRGB(150, 60, 60), 4, function() tpRelativo(100) end)
criarBotao(Body1, "⬇️ -10 (1 andar)",  Color3.fromRGB(90, 60, 60),  5, function() tpRelativo(-10) end)
criarBotao(Body1, "⬇️ -50",             Color3.fromRGB(90, 60, 60),  6, function() tpRelativo(-50) end)

alturaBtn = criarBotao(Body1, "🪂 Andar na Altura: OFF", Color3.fromRGB(60, 90, 150), 7, function()
    if andarAlturaAtivo then pararAndarAltura() else iniciarAndarAltura() end
end)

descerBtn = criarBotao(Body1, "⬇️ Descer / Cair Agora", Color3.fromRGB(150, 70, 70), 8, function()
    pararAndarAltura()
end)

ajustarJanela(Janela1, Body1, 8)

-- ============================================
-- POPULAR JANELA 2 (Base + Anti + Speed)
-- ============================================
baseBtn = criarBotao(Body2, "🏠 Voar até a Base", Color3.fromRGB(60, 90, 150), 1, function() voarAteBase() end)

local antiBtn
antiBtn = criarBotao(Body2, "🛡️ Anti-Ragdoll: ON", Color3.fromRGB(40, 130, 150), 2, function()
    antiRagdollAtivo = not antiRagdollAtivo
    if antiRagdollAtivo then
        aplicarAntiRagdoll(player.Character)
        antiBtn.Text = "🛡️ Anti-Ragdoll: ON"
        antiBtn.BackgroundColor3 = Color3.fromRGB(40, 130, 150)
    else
        removerAntiRagdoll()
        antiBtn.Text = "🛡️ Anti-Ragdoll: OFF"
        antiBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    end
end)

local speedAtivo = false
criarBotao(Body2, "⚡ Speed: OFF", Color3.fromRGB(50, 120, 60), 3, function(btn)
    speedAtivo = not speedAtivo
    local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = speedAtivo and 60 or 16 end
    btn.Text = speedAtivo and "⚡ Speed: ON" or "⚡ Speed: OFF"
    btn.BackgroundColor3 = speedAtivo and Color3.fromRGB(60, 150, 70) or Color3.fromRGB(50, 120, 60)
end)

local puloAtivo = false
criarBotao(Body2, "🦘 Pulo: OFF", Color3.fromRGB(70, 120, 80), 4, function(btn)
    puloAtivo = not puloAtivo
    local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.UseJumpPower = true
        hum.JumpPower = puloAtivo and 120 or 50
    end
    btn.Text = puloAtivo and "🦘 Pulo: ON" or "🦘 Pulo: OFF"
    btn.BackgroundColor3 = puloAtivo and Color3.fromRGB(80, 160, 90) or Color3.fromRGB(70, 120, 80)
end)

ajustarJanela(Janela2, Body2, 4)