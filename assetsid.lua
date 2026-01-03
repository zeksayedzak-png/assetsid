-- Assets ID Scraper - Mobile Version
-- يجمع كل Asset IDs في الماب
-- Usage: loadstring(game:HttpGet("URL"))()

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local gui = player:WaitForChild("PlayerGui")

-- واجهة بسيطة
local screen = Instance.new("ScreenGui")
screen.Name = "AssetsScraper"
screen.Parent = gui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 350, 0, 450)
frame.Position = UDim2.new(0.5, -175, 0.5, -225)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
frame.BorderSizePixel = 0
frame.Parent = screen

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0.05, 0)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Text = "📦 ASSETS ID SCRAPER"
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundColor3 = Color3.fromRGB(0, 120, 215)
title.TextColor3 = Color3.white
title.Font = Enum.Font.GothamBold
title.Parent = frame

local close = Instance.new("TextButton")
close.Text = "✕"
close.Size = UDim2.new(0, 30, 0, 30)
close.Position = UDim2.new(1, -35, 0, 5)
close.BackgroundColor3 = Color3.fromRGB(220, 60, 60)
close.TextColor3 = Color3.white
close.Font = Enum.Font.GothamBold
close.Parent = frame

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -10, 1, -120)
scroll.Position = UDim2.new(0, 5, 0, 50)
scroll.BackgroundTransparency = 1
scroll.Parent = frame

local scanBtn = Instance.new("TextButton")
scanBtn.Text = "🔍 SCAN ASSETS"
scanBtn.Size = UDim2.new(1, -20, 0, 40)
scanBtn.Position = UDim2.new(0, 10, 1, -100)
scanBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 80)
scanBtn.TextColor3 = Color3.white
scanBtn.Font = Enum.Font.GothamBold
scanBtn.Parent = frame

local copyAllBtn = Instance.new("TextButton")
copyAllBtn.Text = "📋 COPY ALL IDs"
copyAllBtn.Size = UDim2.new(1, -20, 0, 40)
copyAllBtn.Position = UDim2.new(0, 10, 1, -55)
copyAllBtn.BackgroundColor3 = Color3.fromRGB(255, 140, 0)
copyAllBtn.TextColor3 = Color3.white
copyAllBtn.Font = Enum.Font.GothamBold
copyAllBtn.Parent = frame

-- دالة البحث عن Asset IDs
local function findAssetIDs()
    local assets = {}
    
    -- البحث في Workspace
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Model") or obj:IsA("Part") or obj:IsA("MeshPart") then
            if obj:IsA("Model") and obj.PrimaryPart then
                if obj.PrimaryPart:FindFirstChild("MeshId") then
                    local meshId = obj.PrimaryPart.MeshId.Value
                    if meshId and meshId ~= "" then
                        table.insert(assets, {
                            Type = "Mesh",
                            ID = meshId,
                            Name = obj.Name,
                            Path = obj:GetFullName()
                        })
                    end
                end
            end
            
            if obj:FindFirstChild("TextureID") then
                local texId = obj.TextureID.Value
                if texId and texId ~= "" then
                    table.insert(assets, {
                        Type = "Texture",
                        ID = texId,
                        Name = obj.Name,
                        Path = obj:GetFullName()
                    })
                end
            end
            
            if obj:FindFirstChild("SoundId") then
                local soundId = obj.SoundId.Value
                if soundId and soundId ~= "" then
                    table.insert(assets, {
                        Type = "Sound",
                        ID = soundId,
                        Name = obj.Name,
                        Path = obj:GetFullName()
                    })
                end
            end
            
            if obj:IsA("Decal") then
                local decalId = obj.Texture
                if decalId and decalId ~= "" then
                    table.insert(assets, {
                        Type = "Decal",
                        ID = decalId,
                        Name = obj.Name,
                        Path = obj:GetFullName()
                    })
                end
            end
        end
    end
    
    -- البحث في Lighting (Skyboxes)
    local lighting = game:GetService("Lighting")
    if lighting:FindFirstChild("Sky") then
        local sky = lighting.Sky
        for _, prop in pairs({"SkyboxFt", "SkyboxBk", "SkyboxLf", "SkyboxRt", "SkyboxUp", "SkyboxDn"}) do
            if sky[prop] then
                table.insert(assets, {
                    Type = "Skybox",
                    ID = sky[prop],
                    Name = prop,
                    Path = "Lighting.Sky." .. prop
                })
            end
        end
    end
    
    return assets
end

-- عرض النتائج
scanBtn.MouseButton1Click:Connect(function()
    for _, child in pairs(scroll:GetChildren()) do
        child:Destroy()
    end
    
    local assets = findAssetIDs()
    local yPos = 5
    
    for i, asset in ipairs(assets) do
        local item = Instance.new("Frame")
        item.Size = UDim2.new(1, -10, 0, 70)
        item.Position = UDim2.new(0, 5, 0, yPos)
        item.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
        item.Parent = scroll
        
        local itemCorner = Instance.new("UICorner")
        itemCorner.CornerRadius = UDim.new(0.05, 0)
        itemCorner.Parent = item
        
        local typeLabel = Instance.new("TextLabel")
        typeLabel.Text = "[" .. asset.Type .. "] " .. asset.Name
        typeLabel.Size = UDim2.new(1, -10, 0, 25)
        typeLabel.Position = UDim2.new(0, 5, 0, 5)
        typeLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
        typeLabel.Font = Enum.Font.Gotham
        typeLabel.TextXAlignment = Enum.TextXAlignment.Left
        typeLabel.Parent = item
        
        local idLabel = Instance.new("TextLabel")
        idLabel.Text = "ID: " .. string.sub(asset.ID, 1, 30) .. "..."
        idLabel.Size = UDim2.new(1, -10, 0, 20)
        idLabel.Position = UDim2.new(0, 5, 0, 30)
        idLabel.TextColor3 = Color3.fromRGB(0, 255, 150)
        idLabel.Font = Enum.Font.GothamBold
        idLabel.TextXAlignment = Enum.TextXAlignment.Left
        idLabel.Parent = item
        
        local pathLabel = Instance.new("TextLabel")
        pathLabel.Text = "Path: " .. string.sub(asset.Path, 1, 30) .. "..."
        pathLabel.Size = UDim2.new(1, -10, 0, 20)
        pathLabel.Position = UDim2.new(0, 5, 0, 50)
        pathLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
        pathLabel.Font = Enum.Font.Gotham
        pathLabel.TextSize = 10
        pathLabel.TextXAlignment = Enum.TextXAlignment.Left
        pathLabel.Parent = item
        
        local copyBtn = Instance.new("TextButton")
        copyBtn.Text = "📋"
        copyBtn.Size = UDim2.new(0, 40, 0, 25)
        copyBtn.Position = UDim2.new(1, -45, 0, 40)
        copyBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 215)
        copyBtn.TextColor3 = Color3.white
        copyBtn.Font = Enum.Font.GothamBold
        copyBtn.Parent = item
        
        copyBtn.MouseButton1Click:Connect(function()
            -- نسخ ID
            if setclipboard then
                setclipboard(asset.ID)
                copyBtn.Text = "✅"
            else
                print("📋 Copied: " .. asset.ID)
                copyBtn.Text = "📋"
            end
            wait(1)
            copyBtn.Text = "📋"
        end)
        
        yPos = yPos + 75
    end
    
    scroll.CanvasSize = UDim2.new(0, 0, 0, yPos + 5)
    title.Text = "📦 FOUND " .. #assets .. " ASSETS"
end)

-- نسخ كل الـ IDs
copyAllBtn.MouseButton1Click:Connect(function()
    local assets = findAssetIDs()
    local allIDs = {}
    
    for _, asset in ipairs(assets) do
        table.insert(allIDs, asset.Type .. ": " .. asset.ID)
    end
    
    local combined = table.concat(allIDs, "\n")
    
    if setclipboard then
        setclipboard(combined)
        copyAllBtn.Text = "✅ ALL COPIED!"
    else
        print("📋 All IDs:\n" .. combined)
        copyAllBtn.Text = "📋 PRINTED!"
    end
    
    wait(2)
    copyAllBtn.Text = "📋 COPY ALL IDs"
end)

-- إغلاق
close.MouseButton1Click:Connect(function()
    screen:Destroy()
end)

-- سحب الواجهة
local dragging = false
local dragStart, startPos

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
    end
end)

game:GetService("UserInputService").InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

-- تشغيل المسح التلقائي
wait(1)
scanBtn:Fire("MouseButton1Click")

print("📦 Assets Scraper Loaded!")
print("Click SCAN ASSETS to find all Asset IDs")
print("Click COPY ALL IDs to copy everything")
