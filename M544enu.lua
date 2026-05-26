local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")
local Humanoid = Character:WaitForChild("Humanoid")

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"))()
local Window = Library:CreateWindow({
    Title = "Blox Fruits | Okhubhere",
    Center = true,
    AutoShow = true,
    TabPadding = 8,
    MenuFadeTime = 0.2
})

local MainTab = Window:CreateTab("เมนูหลัก", 4483362458)
local FarmTab = Window:CreateTab("ฟาร์ม", 4483362458)
local FruitTab = Window:CreateTab("ผลไม้", 4483362458)
local TeleportTab = Window:CreateTab("เทเลพอร์ต", 4483362458)
local MiscTab = Window:CreateTab("อื่นๆ", 4483362458)

local function GetDistance(a, b)
    return (a - b).Magnitude
end

local function Notify(title, text)
    Library:Notify({
        Title = title,
        Content = text,
        Duration = 3
    })
end

local AutoFarm = false
local FarmRadius = 100
local FarmMode = "Closest"

FarmTab:CreateToggle({
    Name = "เปิดฟาร์มอัตโนมัติ",
    CurrentValue = false,
    Callback = function(Value)
        AutoFarm = Value
        Notify("ฟาร์ม", Value and "เปิดใช้งานแล้ว" or "ปิดใช้งานแล้ว")
    end
})

FarmTab:CreateSlider({
    Name = "รัศมีฟาร์ม",
    Range = {50, 300},
    Increment = 10,
    CurrentValue = 100,
    Callback = function(Value)
        FarmRadius = Value
    end
})

RunService.RenderStepped:Connect(function()
    if AutoFarm and Character and HumanoidRootPart then
        local ClosestEnemy, ClosestDistance = nil, math.huge
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("Model") and v ~= Character and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
                local Root = v:FindFirstChild("HumanoidRootPart")
                if Root then
                    local Dist = GetDistance(HumanoidRootPart.Position, Root.Position)
                    if Dist < ClosestDistance and Dist <= FarmRadius then
                        ClosestDistance = Dist
                        ClosestEnemy = v
                    end
                end
            end
        end

        if ClosestEnemy then
            Humanoid:MoveTo(ClosestEnemy.HumanoidRootPart.Position)
            pcall(function()
                ReplicatedStorage.Remotes.Combat:FireServer("Attack", ClosestEnemy)
            end)
        end
    end
end)

local EspFruit = false
local AutoPickup = false
local AlertFruit = false

FruitTab:CreateToggle({
    Name = "แสดงตำแหน่งผลไม้",
    CurrentValue = false,
    Callback = function(Value)
        EspFruit = Value
    end
})

FruitTab:CreateToggle({
    Name = "เก็บผลไม้อัตโนมัติ",
    CurrentValue = false,
    Callback = function(Value)
        AutoPickup = Value
    end
})

FruitTab:CreateToggle({
    Name = "แจ้งเตือนเมื่อผลเกิด",
    CurrentValue = false,
    Callback = function(Value)
        AlertFruit = Value
    end
})

RunService.RenderStepped:Connect(function()
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("Tool") and v.Name:find("Fruit") or v:IsA("Model") and v.Name:find("Fruit") then
            if EspFruit and v:FindFirstChild("Handle") then
                if not v:FindFirstChild("FruitESP") then
                    local ESP = Instance.new("BillboardGui")
                    ESP.Name = "FruitESP"
                    ESP.Adornee = v.Handle
                    ESP.Size = UDim2.new(0, 100, 0, 30)
                    ESP.AlwaysOnTop = true

                    local Text = Instance.new("TextLabel")
                    Text.Parent = ESP
                    Text.Size = UDim2.new(1,0,1,0)
                    Text.BackgroundTransparency = 1
                    Text.Text = v.Name
                    Text.TextColor3 = Color3.new(1,0,0)
                    Text.Font = Enum.Font.GothamBold
                    Text.TextSize = 14
                end
            end

            if AutoPickup and GetDistance(HumanoidRootPart.Position, v.Handle.Position) < 15 then
                firetouchinterest(v.Handle, HumanoidRootPart, 0)
                firetouchinterest(v.Handle, HumanoidRootPart, 1)
                Notify("ผลไม้", "เก็บ "..v.Name.." เรียบร้อย!")
            end
        end
    end
end)

local Islands = {
    ["เกาะเริ่มต้น"] = Vector3.new(1234, 10, 5678),
    ["เกาะทะเลทราย"] = Vector3.new(9876, 10, 5432),
    ["เกาะน้ำแข็ง"] = Vector3.new(4567, 10, 1234),
    ["เมืองท่าเรือ"] = Vector3.new(2345, 10, 6789)
}

for Name, Pos in pairs(Islands) do
    TeleportTab:CreateButton({
        Name = "ไปยัง "..Name,
        Callback = function()
            HumanoidRootPart.CFrame = CFrame.new(Pos)
            Notify("เทเลพอร์ต", "ไปถึง "..Name.." แล้ว!")
        end
    })
end

MiscTab:CreateToggle({
    Name = "วิ่งเร็ว",
    CurrentValue = false,
    Callback = function(Value)
        Humanoid.WalkSpeed = Value and 50 or 16
    end
})

MiscTab:CreateToggle({
    Name = "กระโดดสูง",
    CurrentValue = false,
    Callback = function(Value)
        Humanoid.JumpPower = Value and 100 or 50
    end
})

MiscTab:CreateToggle({
    Name = "บินได้",
    CurrentValue = false,
    Callback = function(Value)
        local Flying = Value
        local Speed = 30

        if Flying then
            RunService.RenderStepped:Connect(function()
                if Flying and Humanoid and Humanoid.Parent then
                    Humanoid.PlatformStand = true
                    local cam = workspace.CurrentCamera
                    local dir = Vector3.new()

                    if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
                    if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
                    if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
                    if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
                    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0,1,0) end
                    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0,1,0) end

                    dir = dir * Speed
                    HumanoidRootPart.Velocity = dir
                end
            end)
        end
    end
})

