-- // MURDER MYSTERY 2 - ULTIMATE SCRIPT v3.0 //
-- // ПОЛНОЕ ВНЕДРЕНИЕ + МЕНЮ РИСОВАНИЯ - ФИКС //

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera

-- // НАСТРОЙКИ //
local Settings = {
    Invisible = false,
    Speed = 16,
    ESP = false,
    NoClip = false,
    GodMode = false,
    Drawing = false,
    BrushColor = Color3.fromRGB(255, 0, 0),
    CanvasDrawing = {},
    PlacingMode = false,
    DrawingOnWall = false,
    ScriptLoaded = false
}

local currentSpeed = 16
local invisConnection = nil
local espConnections = {}
local godModeConnection = nil
local drawingGui = nil
local paintingContainer = nil
local cameraLocked = false
local loadingScreen = nil

-- Палитра цветов
local colorPalette = {
    {name = "Красный", color = Color3.fromRGB(255, 0, 0)},
    {name = "Оранжевый", color = Color3.fromRGB(255, 128, 0)},
    {name = "Желтый", color = Color3.fromRGB(255, 255, 0)},
    {name = "Лайм", color = Color3.fromRGB(128, 255, 0)},
    {name = "Зеленый", color = Color3.fromRGB(0, 255, 0)},
    {name = "Бирюзовый", color = Color3.fromRGB(0, 255, 128)},
    {name = "Голубой", color = Color3.fromRGB(0, 255, 255)},
    {name = "Синий", color = Color3.fromRGB(0, 128, 255)},
    {name = "Фиолетовый", color = Color3.fromRGB(128, 0, 255)},
    {name = "Розовый", color = Color3.fromRGB(255, 0, 255)},
    {name = "Белый", color = Color3.fromRGB(255, 255, 255)},
    {name = "Серый", color = Color3.fromRGB(128, 128, 128)},
    {name = "Черный", color = Color3.fromRGB(0, 0, 0)},
    {name = "Коричневый", color = Color3.fromRGB(139, 69, 19)},
    {name = "Золотой", color = Color3.fromRGB(255, 215, 0)},
    {name = "Темно-красный", color = Color3.fromRGB(180, 0, 0)}
}

-- // ЗАГРУЗОЧНЫЙ ЭКРАН //
local function ShowLoadingScreen()
    loadingScreen = Instance.new("ScreenGui")
    loadingScreen.Name = "LoadingScreen"
    loadingScreen.ResetOnSpawn = false
    loadingScreen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    loadingScreen.Parent = player.PlayerGui
    
    -- Фон
    local bg = Instance.new("Frame")
    bg.Name = "Background"
    bg.Size = UDim2.new(1, 0, 1, 0)
    bg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    bg.BackgroundTransparency = 0.2
    bg.ZIndex = 1000
    bg.Parent = loadingScreen
    
    -- Панель
    local panel = Instance.new("Frame")
    panel.Name = "Panel"
    panel.Size = UDim2.new(0, 280, 0, 160)
    panel.Position = UDim2.new(0.5, -140, 0.5, -80)
    panel.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
    panel.BorderSizePixel = 0
    panel.ZIndex = 1001
    panel.Parent = loadingScreen
    
    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 15)
    
    -- Заголовок
    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1, 0, 0, 40)
    title.Position = UDim2.new(0, 0, 0, 20)
    title.BackgroundTransparency = 1
    title.Text = "⚡ ВНЕДРЕНИЕ В ПЛЕЙС"
    title.TextColor3 = Color3.fromRGB(255, 215, 0)
    title.TextSize = 18
    title.Font = Enum.Font.GothamBlack
    title.ZIndex = 1002
    title.Parent = panel
    
    -- Статус
    local status = Instance.new("TextLabel")
    status.Name = "Status"
    status.Size = UDim2.new(1, 0, 0, 30)
    status.Position = UDim2.new(0, 0, 0, 65)
    status.BackgroundTransparency = 1
    status.Text = "Подключение к серверу..."
    status.TextColor3 = Color3.fromRGB(200, 200, 200)
    status.TextSize = 13
    status.Font = Enum.Font.GothamSemibold
    status.ZIndex = 1002
    status.Parent = panel
    
    -- Прогресс бар
    local progressBg = Instance.new("Frame")
    progressBg.Name = "ProgressBg"
    progressBg.Size = UDim2.new(0.8, 0, 0, 8)
    progressBg.Position = UDim2.new(0.1, 0, 0, 105)
    progressBg.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
    progressBg.BorderSizePixel = 0
    progressBg.ZIndex = 1002
    progressBg.Parent = panel
    Instance.new("UICorner", progressBg).CornerRadius = UDim.new(0, 4)
    
    local progressFill = Instance.new("Frame")
    progressFill.Name = "ProgressFill"
    progressFill.Size = UDim2.new(0, 0, 1, 0)
    progressFill.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
    progressFill.BorderSizePixel = 0
    progressFill.ZIndex = 1003
    progressFill.Parent = progressBg
    Instance.new("UICorner", progressFill).CornerRadius = UDim.new(0, 4)
    
    -- Процент
    local percent = Instance.new("TextLabel")
    percent.Name = "Percent"
    percent.Size = UDim2.new(1, 0, 0, 20)
    percent.Position = UDim2.new(0, 0, 0, 118)
    percent.BackgroundTransparency = 1
    percent.Text = "0%"
    percent.TextColor3 = Color3.fromRGB(255, 215, 0)
    percent.TextSize = 12
    percent.Font = Enum.Font.GothamBold
    percent.ZIndex = 1002
    percent.Parent = panel
    
    -- Загрузка с прогрессом
    spawn(function()
        local steps = {
            {text = "Подключение к серверу...", prog = 0.15},
            {text = "Анализ кода плейса...", prog = 0.30},
            {text = "Внедрение скрипта...", prog = 0.50},
            {text = "Настройка функций...", prog = 0.70},
            {text = "Загрузка рисования...", prog = 0.85},
            {text = "Готово! Запуск...", prog = 1.0}
        }
        
        for _, step in ipairs(steps) do
            status.Text = step.text
            TweenService:Create(progressFill, TweenInfo.new(1.5, Enum.EasingStyle.Linear), {
                Size = UDim2.new(step.prog, 0, 1, 0)
            }):Play()
            
            for i = 0, 15 do
                percent.Text = math.floor(step.prog * 100) .. "%"
                wait(0.1)
            end
        end
        
        wait(1)
        
        -- Удаляем загрузочный экран
        if loadingScreen then
            loadingScreen:Destroy()
            loadingScreen = nil
        end
        
        Settings.ScriptLoaded = true
        CreateMenu()
        print("✅ СКРИПТ УСПЕШНО ВНЕДРЕН!")
    end)
end

-- // БЛОКИРОВКА КАМЕРЫ //
local function lockCamera()
    if cameraLocked then return end
    cameraLocked = true
    local char = player.Character
    if char then
        local humanoid = char:FindFirstChild("Humanoid")
        if humanoid then humanoid.AutoRotate = false end
    end
end

local function unlockCamera()
    if not cameraLocked then return end
    cameraLocked = false
    local char = player.Character
    if char then
        local humanoid = char:FindFirstChild("Humanoid")
        if humanoid then humanoid.AutoRotate = true end
    end
end

-- // ФУНКЦИЯ НЕВИДИМОСТИ //
local function ToggleInvisibility(state)
    local char = player.Character
    if not char then return end
    if state then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") or part:IsA("MeshPart") then part.Transparency = 1 end
            if part:IsA("Accessory") then part.Handle.Transparency = 1 end
        end
    else
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") or part:IsA("MeshPart") then part.Transparency = 0 end
            if part:IsA("Accessory") then part.Handle.Transparency = 0 end
        end
    end
end

-- // ФУНКЦИЯ ESP //
local function ToggleESP(state)
    for _, conn in ipairs(espConnections) do conn:Disconnect() end
    espConnections = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player and plr.Character then
            local h = plr.Character:FindFirstChild("ESP_Highlight")
            if h then h:Destroy() end
        end
    end
    if not state then return end
    
    local function getRole(plr)
        local char = plr.Character
        if not char then return "innocent" end
        for _, c in ipairs(char:GetChildren()) do
            if c:IsA("Tool") then
                local n = c.Name:lower()
                if n:find("gun") or n:find("пистолет") then return "sheriff"
                elseif n:find("knife") or n:find("нож") then return "murderer" end
            end
        end
        return "innocent"
    end
    
    local function createESP(plr)
        if plr == player then return end
        local function apply()
            local char = plr.Character
            if not char then return end
            local old = char:FindFirstChild("ESP_Highlight")
            if old then old:Destroy() end
            local hl = Instance.new("Highlight")
            hl.Name = "ESP_Highlight"
            hl.FillTransparency = 0.4
            hl.OutlineTransparency = 0.2
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            local role = getRole(plr)
            if role == "sheriff" then hl.FillColor = Color3.fromRGB(0,100,255)
            elseif role == "murderer" then hl.FillColor = Color3.fromRGB(255,0,0)
            else hl.FillColor = Color3.fromRGB(0,255,0) end
            hl.Parent = char
        end
        apply()
        table.insert(espConnections, plr.CharacterAdded:Connect(function() wait(0.3) if Settings.ESP then apply() end end))
    end
    for _, plr in ipairs(Players:GetPlayers()) do createESP(plr) end
    table.insert(espConnections, Players.PlayerAdded:Connect(function(plr) wait(0.5) if Settings.ESP then createESP(plr) end end))
end

-- // СКОРОСТЬ И БЕССМЕРТИЕ //
local function UpdateSpeed()
    local char = player.Character
    if not char then return end
    local h = char:FindFirstChild("Humanoid")
    if h then h.WalkSpeed = currentSpeed end
end

local function ToggleGodMode(state)
    if godModeConnection then godModeConnection:Disconnect(); godModeConnection = nil end
    if not state then return end
    godModeConnection = RunService.Heartbeat:Connect(function()
        local char = player.Character
        if not char then return end
        local h = char:FindFirstChild("Humanoid")
        if h then h.Health = h.MaxHealth end
    end)
end

-- // КОНТЕЙНЕР ДЛЯ РИСУНКОВ //
local function getPaintingContainer()
    if paintingContainer and paintingContainer.Parent then
        return paintingContainer
    end
    paintingContainer = Instance.new("Folder")
    paintingContainer.Name = "GraffitiWall"
    paintingContainer.Parent = Workspace
    return paintingContainer
end

-- // ТОЧКА НА СТЕНЕ //
local function drawDotOnWall(position, normal, color)
    local container = getPaintingContainer()
    local dot = Instance.new("Part")
    dot.Name = "PaintDot"
    dot.Size = Vector3.new(0.15, 0.15, 0.01)
    dot.Shape = Enum.PartType.Cylinder
    dot.Anchored = true
    dot.CanCollide = false
    dot.Color = color
    dot.Material = Enum.Material.SmoothPlastic
    dot.Transparency = 0
    if normal then
        dot.CFrame = CFrame.new(position, position + normal) * CFrame.new(0, 0, -0.005)
    else
        dot.CFrame = CFrame.new(position)
    end
    dot.Parent = container
end

-- // РАЗМЕЩЕНИЕ РИСУНКА //
local function placeDrawingOnSurface(position, normal)
    local canvasData = Settings.CanvasDrawing
    if #canvasData == 0 then return end
    
    local minX, maxX, minY, maxY = 100, 0, 100, 0
    for _, p in ipairs(canvasData) do
        if p.x < minX then minX = p.x end
        if p.x > maxX then maxX = p.x end
        if p.y < minY then minY = p.y end
        if p.y > maxY then maxY = p.y end
    end
    
    local w = maxX - minX + 1
    local h = maxY - minY + 1
    local scale = 0.15
    
    local right = Vector3.new(1, 0, 0)
    local up = Vector3.new(0, 1, 0)
    
    if math.abs(normal.Y) < 0.7 then
        up = Vector3.new(0, 1, 0)
        right = normal:Cross(up).Unit
        if right.Magnitude < 0.1 then right = Vector3.new(1, 0, 0) end
    else
        right = Vector3.new(1, 0, 0)
        up = Vector3.new(0, 0, 1)
    end
    
    local startPos = position - (right * (w * scale / 2)) - (up * (h * scale / 2))
    local container = getPaintingContainer()
    
    -- Фон
    local bg = Instance.new("Part")
    bg.Name = "DrawingBG"
    bg.Size = Vector3.new(w * scale + 0.1, h * scale + 0.1, 0.02)
    bg.Anchored = true
    bg.CanCollide = false
    bg.Color = Color3.fromRGB(255, 255, 255)
    bg.Material = Enum.Material.SmoothPlastic
    bg.Transparency = 0.1
    bg.CFrame = CFrame.fromMatrix(position, right, up, normal) * CFrame.new(0, 0, 0.01)
    bg.Parent = container
    
    -- Точки
    for _, pd in ipairs(canvasData) do
        local px = (pd.x - minX) * scale
        local py = (pd.y - minY) * scale
        local pos = startPos + (right * px) + (up * py)
        drawDotOnWall(pos, normal, pd.color)
    end
    
    Settings.CanvasDrawing = {}
end

-- // МЕНЮ РИСОВАНИЯ //
local function CreateDrawingMenu()
    if drawingGui then
        drawingGui:Destroy(); drawingGui = nil
        Settings.Drawing = false; Settings.DrawingOnWall = false
        unlockCamera()
        return
    end
    
    Settings.Drawing = true
    Settings.CanvasDrawing = {}
    lockCamera()
    
    drawingGui = Instance.new("ScreenGui")
    drawingGui.Name = "DrawingMenu"
    drawingGui.ResetOnSpawn = false
    drawingGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    drawingGui.Parent = player.PlayerGui
    
    -- Затемнение
    local overlay = Instance.new("Frame")
    overlay.Size = UDim2.new(1, 0, 1, 0)
    overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    overlay.BackgroundTransparency = 0.4
    overlay.ZIndex = 99
    overlay.Parent = drawingGui
    
    -- Панель
    local panel = Instance.new("Frame")
    panel.Size = UDim2.new(0, 310, 0, 350)
    panel.Position = UDim2.new(0.5, -155, 0.5, -175)
    panel.BackgroundColor3 = Color3.fromRGB(22, 22, 35)
    panel.BorderSizePixel = 0
    panel.ZIndex = 100
    panel.Parent = drawingGui
    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 14)
    
    -- Заголовок
    local hdr = Instance.new("Frame")
    hdr.Size = UDim2.new(1, 0, 0, 42)
    hdr.BackgroundColor3 = Color3.fromRGB(32, 32, 50)
    hdr.BorderSizePixel = 0
    hdr.ZIndex = 101
    hdr.Parent = panel
    Instance.new("UICorner", hdr).CornerRadius = UDim.new(0, 14)
    
    local ttl = Instance.new("TextLabel")
    ttl.Size = UDim2.new(1, -70, 1, 0)
    ttl.Position = UDim2.new(0, 15, 0, 0)
    ttl.BackgroundTransparency = 1
    ttl.Text = "🎨 РИСОВАНИЕ"
    ttl.TextColor3 = Color3.fromRGB(255, 255, 255)
    ttl.TextSize = 16
    ttl.Font = Enum.Font.GothamBold
    ttl.TextXAlignment = Enum.TextXAlignment.Left
    ttl.ZIndex = 102
    ttl.Parent = hdr
    
    local cls = Instance.new("TextButton")
    cls.Size = UDim2.new(0, 60, 0, 30)
    cls.Position = UDim2.new(1, -65, 0, 6)
    cls.BackgroundColor3 = Color3.fromRGB(255, 55, 55)
    cls.BorderSizePixel = 0
    cls.Text = "ЗАКРЫТЬ"
    cls.TextColor3 = Color3.fromRGB(255, 255, 255)
    cls.TextSize = 10
    cls.Font = Enum.Font.GothamBold
    cls.ZIndex = 102
    cls.Parent = hdr
    Instance.new("UICorner", cls).CornerRadius = UDim.new(0, 6)
    
    cls.MouseButton1Click:Connect(function()
        Settings.Drawing = false; Settings.DrawingOnWall = false
        unlockCamera()
        if drawingGui then drawingGui:Destroy(); drawingGui = nil end
    end)
    
    -- Контент
    local cnt = Instance.new("Frame")
    cnt.Size = UDim2.new(1, -20, 1, -50)
    cnt.Position = UDim2.new(0, 10, 0, 46)
    cnt.BackgroundTransparency = 1
    cnt.ZIndex = 101
    cnt.Parent = panel
    
    -- Заголовок холста
    local canvasTitle = Instance.new("TextLabel")
    canvasTitle.Size = UDim2.new(1, 0, 0, 18)
    canvasTitle.BackgroundTransparency = 1
    canvasTitle.Text = "🖼️ ХОЛСТ (рисуй пальцем):"
    canvasTitle.TextColor3 = Color3.fromRGB(200, 200, 200)
    canvasTitle.TextSize = 10
    canvasTitle.Font = Enum.Font.GothamBold
    canvasTitle.TextXAlignment = Enum.TextXAlignment.Left
    canvasTitle.ZIndex = 102
    canvasTitle.Parent = cnt
    
    -- ХОЛСТ
    local canvas = Instance.new("Frame")
    canvas.Size = UDim2.new(1, 0, 0, 140)
    canvas.Position = UDim2.new(0, 0, 0, 20)
    canvas.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    canvas.BorderSizePixel = 2
    canvas.BorderColor3 = Color3.fromRGB(100, 100, 100)
    canvas.ZIndex = 102
    canvas.ClipsDescendants = true
    canvas.Parent = cnt
    Instance.new("UICorner", canvas).CornerRadius = UDim.new(0, 8)
    
    local hint = Instance.new("TextLabel")
    hint.Size = UDim2.new(1, 0, 1, 0)
    hint.BackgroundTransparency = 1
    hint.Text = "✍️ РИСУЙ ЗДЕСЬ ПАЛЬЦЕМ"
    hint.TextColor3 = Color3.fromRGB(180, 180, 180)
    hint.TextSize = 14
    hint.Font = Enum.Font.GothamBold
    hint.ZIndex = 103
    hint.Parent = canvas
    
    -- Рисование
    local drawing = false
    local lastPt = nil
    
    local function smoothDraw(input)
        if not drawing then return end
        local cp = canvas.AbsolutePosition
        local cs = canvas.AbsoluteSize
        local pt = Vector2.new(
            math.clamp((input.Position.X - cp.X) / cs.X, 0.01, 0.99),
            math.clamp((input.Position.Y - cp.Y) / cs.Y, 0.01, 0.99)
        )
        
        if lastPt then
            local segments = 30
            for i = 0, segments do
                local t = i / segments
                local p = lastPt:Lerp(pt, t)
                local gx = math.floor(p.X * 80)
                local gy = math.floor(p.Y * 40)
                
                local dup = false
                for _, d in ipairs(Settings.CanvasDrawing) do
                    if d.x == gx and d.y == gy then dup = true; break end
                end
                
                if not dup then
                    table.insert(Settings.CanvasDrawing, {x = gx, y = gy, color = Settings.BrushColor})
                    local dot = Instance.new("Frame")
                    dot.Size = UDim2.new(0, 6, 0, 6)
                    dot.Position = UDim2.new(p.X, -3, p.Y, -3)
                    dot.BackgroundColor3 = Settings.BrushColor
                    dot.BorderSizePixel = 0
                    dot.ZIndex = 105
                    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
                    dot.Parent = canvas
                end
            end
        else
            local gx = math.floor(pt.X * 80)
            local gy = math.floor(pt.Y * 40)
            table.insert(Settings.CanvasDrawing, {x = gx, y = gy, color = Settings.BrushColor})
            local dot = Instance.new("Frame")
            dot.Size = UDim2.new(0, 6, 0, 6)
            dot.Position = UDim2.new(pt.X, -3, pt.Y, -3)
            dot.BackgroundColor3 = Settings.BrushColor
            dot.BorderSizePixel = 0
            dot.ZIndex = 105
            Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
            dot.Parent = canvas
        end
        lastPt = pt
    end
    
    canvas.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            drawing = true; lastPt = nil; hint.Visible = false; smoothDraw(input)
        end
    end)
    canvas.InputEnded:Connect(function() drawing = false; lastPt = nil end)
    UserInputService.InputChanged:Connect(function(input)
        if drawing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            smoothDraw(input)
        end
    end)
    
    -- Цвета
    local colorLabel = Instance.new("TextLabel")
    colorLabel.Size = UDim2.new(1, 0, 0, 18)
    colorLabel.Position = UDim2.new(0, 0, 0, 168)
    colorLabel.BackgroundTransparency = 1
    colorLabel.Text = "🎯 ВЫБЕРИ ЦВЕТ:"
    colorLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    colorLabel.TextSize = 10
    colorLabel.Font = Enum.Font.GothamBold
    colorLabel.TextXAlignment = Enum.TextXAlignment.Left
    colorLabel.ZIndex = 102
    colorLabel.Parent = cnt
    
    local cg = Instance.new("Frame")
    cg.Size = UDim2.new(1, 0, 0, 60)
    cg.Position = UDim2.new(0, 0, 0, 188)
    cg.BackgroundTransparency = 1
    cg.ZIndex = 102
    cg.Parent = cnt
    
    local gl = Instance.new("UIGridLayout")
    gl.CellSize = UDim2.new(0, 32, 0, 28)
    gl.CellPadding = UDim2.new(0, 3, 0, 2)
    gl.FillDirection = Enum.FillDirection.Horizontal
    gl.Parent = cg
    
    for _, cd in ipairs(colorPalette) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 32, 0, 28)
        btn.BackgroundColor3 = cd.color
        btn.BorderSizePixel = 0
        btn.Text = ""
        btn.ZIndex = 103
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
        
        local st = Instance.new("UIStroke", btn)
        st.Thickness = (Settings.BrushColor == cd.color) and 3 or 0
        st.Color = Color3.fromRGB(255, 255, 255)
        
        btn.MouseButton1Click:Connect(function()
            Settings.BrushColor = cd.color
            for _, c in ipairs(cg:GetChildren()) do
                if c:IsA("TextButton") and c:FindFirstChild("UIStroke") then
                    c.UIStroke.Thickness = 0
                end
            end
            st.Thickness = 3
        end)
        btn.Parent = cg
    end
    
    -- Кнопки
    local clearBtn = Instance.new("TextButton")
    clearBtn.Size = UDim2.new(0, 130, 0, 36)
    clearBtn.Position = UDim2.new(0, 0, 0, 258)
    clearBtn.BackgroundColor3 = Color3.fromRGB(255, 140, 0)
    clearBtn.BorderSizePixel = 0
    clearBtn.Text = "🗑️ ОЧИСТИТЬ ХОЛСТ"
    clearBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    clearBtn.TextSize = 11
    clearBtn.Font = Enum.Font.GothamBold
    clearBtn.ZIndex = 102
    clearBtn.Parent = cnt
    Instance.new("UICorner", clearBtn).CornerRadius = UDim.new(0, 8)
    
    clearBtn.MouseButton1Click:Connect(function()
        Settings.CanvasDrawing = {}
        for _, c in ipairs(canvas:GetChildren()) do
            if c:IsA("Frame") and c ~= hint then c:Destroy() end
        end
        hint.Visible = true
    end)
    
    local placeBtn = Instance.new("TextButton")
    placeBtn.Size = UDim2.new(0, 150, 0, 36)
    placeBtn.Position = UDim2.new(1, -150, 0, 258)
    placeBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 80)
    placeBtn.BorderSizePixel = 0
    placeBtn.Text = "✅ РАЗМЕСТИТЬ НА СТЕНЕ"
    placeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    placeBtn.TextSize = 11
    placeBtn.Font = Enum.Font.GothamBold
    placeBtn.ZIndex = 102
    placeBtn.Parent = cnt
    Instance.new("UICorner", placeBtn).CornerRadius = UDim.new(0, 8)
    
    placeBtn.MouseButton1Click:Connect(function()
        if #Settings.CanvasDrawing == 0 then return end
        
        Settings.DrawingOnWall = true
        drawingGui.Enabled = false
        
        local ph = Instance.new("TextLabel")
        ph.Name = "PlaceHint"
        ph.Size = UDim2.new(0, 280, 0, 50)
        ph.Position = UDim2.new(0.5, -140, 0.8, 0)
        ph.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        ph.BackgroundTransparency = 0.25
        ph.BorderSizePixel = 0
        ph.Text = "👆 НАЖМИ НА СТЕНУ/ПОЛ\nЧТОБЫ РАЗМЕСТИТЬ РИСУНОК"
        ph.TextColor3 = Color3.fromRGB(255, 255, 255)
        ph.TextSize = 12
        ph.Font = Enum.Font.GothamBold
        ph.TextYAlignment = Enum.TextYAlignment.Center
        ph.ZIndex = 200
        ph.Parent = drawingGui
        Instance.new("UICorner", ph).CornerRadius = UDim.new(0, 10)
    end)
end

-- // ГЛАВНОЕ МЕНЮ //
local function CreateMenu()
    local gui = Instance.new("ScreenGui")
    gui.Name = "UltimateMenu"
    gui.ResetOnSpawn = false
    gui.Parent = player.PlayerGui
    
    local tb = Instance.new("TextButton")
    tb.Size = UDim2.new(0, 55, 0, 55)
    tb.Position = UDim2.new(0, 15, 0.5, -100)
    tb.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    tb.BackgroundTransparency = 0.15
    tb.BorderSizePixel = 0
    tb.Text = "⚡"
    tb.TextColor3 = Color3.fromRGB(255, 215, 0)
    tb.TextScaled = true
    tb.Font = Enum.Font.GothamBold
    tb.ZIndex = 10
    tb.Parent = gui
    
    local mp = Instance.new("Frame")
    mp.Size = UDim2.new(0, 220, 0, 400)
    mp.Position = UDim2.new(0, -230, 0.5, -200)
    mp.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
    mp.BackgroundTransparency = 0.08
    mp.BorderSizePixel = 0
    mp.ZIndex = 9
    mp.Parent = gui
    
    local tf = Instance.new("Frame")
    tf.Size = UDim2.new(1, 0, 0, 50)
    tf.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
    tf.BackgroundTransparency = 0.2
    tf.BorderSizePixel = 0
    tf.ZIndex = 9
    tf.Parent = mp
    
    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, 0, 1, 0)
    t.BackgroundTransparency = 1
    t.Text = "⚡ ULTIMATE ⚡"
    t.TextColor3 = Color3.fromRGB(255, 215, 0)
    t.TextScaled = true
    t.Font = Enum.Font.GothamBlack
    t.ZIndex = 10
    t.Parent = tf
    
    local sf = Instance.new("ScrollingFrame")
    sf.Size = UDim2.new(1, 0, 1, -55)
    sf.Position = UDim2.new(0, 0, 0, 55)
    sf.BackgroundTransparency = 1
    sf.BorderSizePixel = 0
    sf.ScrollBarThickness = 2
    sf.CanvasSize = UDim2.new(0, 0, 0, 450)
    sf.ZIndex = 9
    sf.Parent = mp
    
    local function btn(icon, name, y)
        local bf = Instance.new("Frame")
        bf.Size = UDim2.new(0.85, 0, 0, 40)
        bf.Position = UDim2.new(0.075, 0, 0, y)
        bf.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
        bf.BackgroundTransparency = 0.3
        bf.BorderSizePixel = 0
        bf.ZIndex = 9
        bf.Parent = sf
        
        local il = Instance.new("TextLabel")
        il.Size = UDim2.new(0, 32, 1, 0)
        il.BackgroundTransparency = 1        il.Text = icon
        il.TextSize = 18
        il.TextColor3 = Color3.fromRGB(255, 255, 255)
        il.Font = Enum.Font.GothamBold
        il.ZIndex = 10
        il.Parent = bf
        
        local nl = Instance.new("TextLabel")
        nl.Size = UDim2.new(1, -38, 1, 0)
        nl.Position = UDim2.new(0, 38, 0, 0)
        nl.BackgroundTransparency = 1
        nl.Text = name
        nl.TextSize = 13
        nl.TextColor3 = Color3.fromRGB(255, 255, 255)
        nl.Font = Enum.Font.GothamSemibold
        nl.TextXAlignment = Enum.TextXAlignment.Left
        nl.ZIndex = 10
        nl.Parent = bf
        
        local bu = Instance.new("TextButton")
        bu.Size = UDim2.new(1, 0, 1, 0)
        bu.BackgroundTransparency = 1
        bu.Text = ""
        bu.ZIndex = 11
        bu.Parent = bf
        
        bu.MouseEnter:Connect(function() TweenService:Create(bf, TweenInfo.new(0.2), {BackgroundTransparency = 0.1}):Play() end)
        bu.MouseLeave:Connect(function() TweenService:Create(bf, TweenInfo.new(0.2), {BackgroundTransparency = 0.3}):Play() end)
        
        return bu, nl
    end
    
    local y = 10
    local invisBtn, invL = btn("👻", "НЕВИДИМОСТЬ [ВЫКЛ]", y)
    invisBtn.MouseButton1Click:Connect(function()
        Settings.Invisible = not Settings.Invisible
        ToggleInvisibility(Settings.Invisible)
        invL.Text = Settings.Invisible and "НЕВИДИМОСТЬ [ВКЛ]" or "НЕВИДИМОСТЬ [ВЫКЛ]"
        if Settings.Invisible then
            if invisConnection then invisConnection:Disconnect() end
            invisConnection = RunService.Heartbeat:Connect(function()
                if Settings.Invisible and player.Character then ToggleInvisibility(true) end
            end)
        else
            if invisConnection then invisConnection:Disconnect(); invisConnection = nil end
        end
    end)
    y = y + 50
    
    local espBtn, espL = btn("👁️", "ESP [ВЫКЛ]", y)
    espBtn.MouseButton1Click:Connect(function()
        Settings.ESP = not Settings.ESP
        espL.Text = Settings.ESP and "ESP [ВКЛ]" or "ESP [ВЫКЛ]"
        ToggleESP(Settings.ESP)
    end)
    y = y + 50
    
    local drawBtn, drawL = btn("🎨", "РИСОВАНИЕ [ВЫКЛ]", y)
    drawBtn.MouseButton1Click:Connect(function()
        if Settings.Drawing then
            Settings.Drawing = false; Settings.DrawingOnWall = false
            drawL.Text = "РИСОВАНИЕ [ВЫКЛ]"
            unlockCamera()
            if drawingGui then drawingGui:Destroy(); drawingGui = nil end
        else
            Settings.Drawing = true
            drawL.Text = "РИСОВАНИЕ [ВКЛ]"
            CreateDrawingMenu()
        end
    end)
    y = y + 50
    
    local noclipBtn, noclipL = btn("🔓", "НОКЛИП [ВЫКЛ]", y)
    noclipBtn.MouseButton1Click:Connect(function()
        Settings.NoClip = not Settings.NoClip
        noclipL.Text = Settings.NoClip and "НОКЛИП [ВКЛ]" or "НОКЛИП [ВЫКЛ]"
    end)
    y = y + 50
    
    local speedBtn, speedL = btn("⚡", "СКОРОСТЬ: 16", y)
    speedBtn.MouseButton1Click:Connect(function()
        currentSpeed = currentSpeed + 4
        if currentSpeed > 100 then currentSpeed = 16 end
        speedL.Text = "СКОРОСТЬ: " .. currentSpeed
        UpdateSpeed()
    end)
    y = y + 50
    
    local godBtn, godL = btn("🛡️", "БЕССМЕРТИЕ [ВЫКЛ]", y)
    godBtn.MouseButton1Click:Connect(function()
        Settings.GodMode = not Settings.GodMode
        godL.Text = Settings.GodMode and "БЕССМЕРТИЕ [ВКЛ]" or "БЕССМЕРТИЕ [ВЫКЛ]"
        ToggleGodMode(Settings.GodMode)
    end)
    y = y + 60
    
    -- Выход
    local ef = Instance.new("Frame")
    ef.Size = UDim2.new(0.85, 0, 0, 40)
    ef.Position = UDim2.new(0.075, 0, 0, y)
    ef.BackgroundColor3 = Color3.fromRGB(200, 30, 30)
    ef.BackgroundTransparency = 0.3
    ef.BorderSizePixel = 0
    ef.ZIndex = 9
    ef.Parent = sf
    
    local el = Instance.new("TextLabel")
    el.Size = UDim2.new(1, 0, 1, 0)
    el.BackgroundTransparency = 1
    el.Text = "❌ ВЫКЛЮЧИТЬ ВСЁ"
    el.TextSize = 13
    el.TextColor3 = Color3.fromRGB(255, 255, 255)
    el.Font = Enum.Font.GothamBold
    el.ZIndex = 10
    el.Parent = ef
    
    local eb = Instance.new("TextButton")
    eb.Size = UDim2.new(1, 0, 1, 0)
    eb.BackgroundTransparency = 1
    eb.Text = ""
    eb.ZIndex = 11
    eb.Parent = ef
    
    eb.MouseButton1Click:Connect(function()
        Settings.Invisible = false; Settings.ESP = false; Settings.NoClip = false
        Settings.GodMode = false; Settings.Drawing = false; Settings.DrawingOnWall = false
        if invisConnection then invisConnection:Disconnect() end
        if godModeConnection then godModeConnection:Disconnect() end
        ToggleInvisibility(false); ToggleESP(false); ToggleGodMode(false)
        unlockCamera()
        if drawingGui then drawingGui:Destroy(); drawingGui = nil end
        gui:Destroy()
    end)
    
    sf.CanvasSize = UDim2.new(0, 0, 0, y + 50)
    
    -- Анимации меню
    local open = false
    local tOpen = TweenService:Create(mp, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.new(0, 15, 0.5, -200)})
    local tClose = TweenService:Create(mp, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = UDim2.new(0, -230, 0.5, -200)})
    
    tb.MouseButton1Click:Connect(function()
        open = not open
        if open then tOpen:Play() else tClose:Play() end
    end)
    
    -- Перетаскивание
    local drag = false
    local ds = Vector2.new(0, 0)
    tb.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            drag = true
            ds = Vector2.new(input.Position.X - tb.AbsolutePosition.X, input.Position.Y - tb.AbsolutePosition.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function() drag = false end)
    UserInputService.InputChanged:Connect(function(input)
        if drag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            tb.Position = UDim2.new(0, input.Position.X - ds.X, 0, input.Position.Y - ds.Y)
            if open then mp.Position = UDim2.new(0, input.Position.X - ds.X + 70, 0, input.Position.Y - ds.Y) end
        end
    end)
end

-- // ОСНОВНОЙ ЦИКЛ //
RunService.RenderStepped:Connect(function()
    if not Settings.ScriptLoaded then return end
    
    local char = player.Character
    if not char then return end
    
    if Settings.NoClip then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
    end
    UpdateSpeed()
    
    -- Размещение рисунка
    if Settings.DrawingOnWall and drawingGui then
        if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or UserInputService:IsMouseButtonPressed(Enum.UserInputType.Touch) then
            local mouse = player:GetMouse()
            local ray = camera:ScreenPointToRay(mouse.X, mouse.Y)
            local rp = RaycastParams.new()
            rp.FilterType = Enum.RaycastFilterType.Blacklist
            rp.FilterDescendantsInstances = {char}
            local result = Workspace:Raycast(ray.Origin, ray.Direction * 500, rp)
            
            if result then
                placeDrawingOnSurface(result.Position, result.Normal)
                Settings.DrawingOnWall = false
                
                local h = drawingGui:FindFirstChild("PlaceHint")
                if h then h:Destroy() end
                drawingGui.Enabled = true
            end
        end
    end
end)

player.CharacterAdded:Connect(function(char)
    wait(0.5)
    if Settings.Invisible then ToggleInvisibility(true) end
    if Settings.GodMode then ToggleGodMode(true) end
    UpdateSpeed()
end)

-- ЗАПУСК
ShowLoadingScreen()
