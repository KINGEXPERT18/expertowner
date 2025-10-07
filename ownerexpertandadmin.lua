--[[
Admin All-in-One Compact & Responsive
LocalScript, paste di StarterGui
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer

-- RemoteEvent setup
local RE = ReplicatedStorage:FindFirstChild("AdminCommandRE") or Instance.new("RemoteEvent",ReplicatedStorage)
RE.Name = "AdminCommandRE"
local ACK = ReplicatedStorage:FindFirstChild("AdminCommandAckRE") or Instance.new("RemoteEvent",ReplicatedStorage)
ACK.Name = "AdminCommandAckRE"

-- Server-side handler (runtime)
if game:GetService("RunService"):IsServer() then
    local Banned = {}
    local AdminList = {[game.CreatorId]=true}
    RE.OnServerEvent:Connect(function(invoker,action,targetName,reason)
        if not AdminList[invoker.UserId] then
            ACK:FireClient(invoker,{success=false,action=action,message="You are not admin"})
            return
        end
        local target = Players:FindFirstChild(targetName)
        if not target then
            ACK:FireClient(invoker,{success=false,action=action,message="Player not found"})
            return
        end
        if action=="Kick" then
            target:Kick(reason or "Kicked by admin")
            ACK:FireClient(invoker,{success=true,action="Kick",message="Kicked "..target.Name})
        elseif action=="Ban" then
            Banned[target.UserId]=true
            target:Kick(reason or "Banned by admin")
            ACK:FireClient(invoker,{success=true,action="Ban",message="Banned "..target.Name})
        else
            ACK:FireClient(invoker,{success=false,action=action,message="Unknown action"})
        end
    end)
    Players.PlayerAdded:Connect(function(plr)
        if Banned[plr.UserId] then plr:Kick("You are banned") end
    end)
end

-- ======== UI ========
local ScreenGui = Instance.new("ScreenGui",player:WaitForChild("PlayerGui"))
ScreenGui.Name="AdminUIAllInOne"

local MainFrame = Instance.new("Frame",ScreenGui)
MainFrame.Size = UDim2.new(0,400,0,500) -- compact
MainFrame.Position = UDim2.new(0,50,0,50)
MainFrame.BackgroundColor3 = Color3.fromRGB(30,30,30)
MainFrame.BorderSizePixel = 0

-- ===== Dragging via Title Bar =====
local dragging = false
local dragStart = nil
local startPos = nil
local dragInput = nil

-- Title
local Title = Instance.new("TextLabel", MainFrame)
Title.Size = UDim2.new(1,0,0,30)
Title.Position = UDim2.new(0,0,0,0)
Title.Text = "★OWNER+ADMIN★"
Title.TextColor3 = Color3.fromRGB(255,215,0)
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.SourceSansBold
Title.TextScaled = true
Title.Active = true

Title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)
Title.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(0, startPos.X.Offset + delta.X, 0, startPos.Y.Offset + delta.Y)
    end
end)

-- ===== Resize =====
local resize = Instance.new("Frame",MainFrame)
resize.Size=UDim2.new(0,20,0,20)
resize.Position=UDim2.new(1,-20,1,-20)
resize.BackgroundColor3=Color3.fromRGB(100,100,100)
resize.BorderSizePixel=0
local resizing, resizeStart, startSize
resize.InputBegan:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 then
        resizing=true; resizeStart=input.Position; startSize=MainFrame.Size
        input.Changed:Connect(function()
            if input.UserInputState==Enum.UserInputState.End then resizing=false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseMovement and resizing then
        local delta = input.Position - resizeStart
        MainFrame.Size = UDim2.new(0, math.clamp(startSize.X.Offset+delta.X,300,1000),
                                    0, math.clamp(startSize.Y.Offset+delta.Y,400,1000))
        -- Update responsive children
        SearchBox.Size = UDim2.new(0.95,0,0,0.06*MainFrame.AbsoluteSize.Y)
        ScrollFrame.Size = UDim2.new(0.95,0,0.75,0)
        ScrollFrame.Position = UDim2.new(0.025,0,0.12,0)
    end
end)

-- ===== Minimize / Maximize =====
local MinBtn = Instance.new("TextButton", MainFrame)
MinBtn.Size = UDim2.new(0,30,0,30)
MinBtn.Position = UDim2.new(1,-35,0,0)
MinBtn.Text = "_"
MinBtn.Font = Enum.Font.SourceSansBold
MinBtn.TextSize = 24
MinBtn.TextColor3 = Color3.fromRGB(255,255,255)
MinBtn.BackgroundColor3 = Color3.fromRGB(70,70,70)
MinBtn.BorderSizePixel = 0

local isMinimized = false
local originalSize = MainFrame.Size
MinBtn.MouseButton1Click:Connect(function()
    if isMinimized then
        MainFrame.Size = originalSize
        isMinimized = false
        MinBtn.Text = "_"
    else
        originalSize = MainFrame.Size
        MainFrame.Size = UDim2.new(originalSize.X.Scale, originalSize.X.Offset, 0, 30)
        isMinimized = true
        MinBtn.Text = "▢"
    end
end)

-- ===== Search & Scroll responsive =====
local SearchBox = Instance.new("TextBox",MainFrame)
SearchBox.Size = UDim2.new(0.95,0,0,0.06*MainFrame.AbsoluteSize.Y)
SearchBox.Position = UDim2.new(0.025,0,0.07,0)
SearchBox.PlaceholderText = "Search player..."
SearchBox.TextColor3 = Color3.fromRGB(255,255,255)
SearchBox.BackgroundColor3 = Color3.fromRGB(50,50,50)

local ScrollFrame = Instance.new("ScrollingFrame",MainFrame)
ScrollFrame.Size = UDim2.new(0.95,0,0.75,0)
ScrollFrame.Position = UDim2.new(0.025,0,0.12,0)
ScrollFrame.CanvasSize = UDim2.new(0,0,0,0)
ScrollFrame.ScrollBarThickness = 10
ScrollFrame.BackgroundColor3 = Color3.fromRGB(40,40,40)
ScrollFrame.BorderSizePixel = 0
ScrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
local UIList = Instance.new("UIListLayout",ScrollFrame)
UIList.SortOrder = Enum.SortOrder.LayoutOrder
UIList.Padding = UDim.new(0,5)

-- ===== Toast notif =====
local function Toast(text,color)
    local toast=Instance.new("Frame",ScreenGui)
    toast.Size=UDim2.new(0,300,0,50)
    toast.Position=UDim2.new(1,10,0.5,-25)
    toast.BackgroundColor3=color or Color3.fromRGB(0,150,50)
    toast.BorderSizePixel=0
    local label=Instance.new("TextLabel",toast)
    label.Size=UDim2.new(1,0,1,0)
    label.BackgroundTransparency=1
    label.Text=text
    label.TextColor3=Color3.fromRGB(255,255,255)
    label.Font=Enum.Font.SourceSansBold
    label.TextSize=18
    label.TextWrapped=true
    local tween=TweenService:Create(toast,TweenInfo.new(0.5),{Position=UDim2.new(1,-310,0.5,-25)})
    tween:Play()
    tween.Completed:Connect(function()
        wait(2)
        local fade=TweenService:Create(toast,TweenInfo.new(0.5),{Position=UDim2.new(1,10,0.5,-25)})
        fade:Play()
        fade.Completed:Connect(function() toast:Destroy() end)
    end)
end

-- ===== Player list + Actions responsive =====
local playerRows={}
local currentAction=nil

local ConfirmPopup=Instance.new("Frame",ScreenGui)
ConfirmPopup.Size=UDim2.new(0,300,0,150)
ConfirmPopup.Position=UDim2.new(0.5,-150,0.5,-75)
ConfirmPopup.BackgroundColor3=Color3.fromRGB(60,60,60)
ConfirmPopup.Visible=false

local PopupText=Instance.new("TextLabel",ConfirmPopup)
PopupText.Size=UDim2.new(1,-20,0.6,0); PopupText.Position=UDim2.new(0,10,0,10)
PopupText.TextColor3=Color3.fromRGB(255,255,255); PopupText.BackgroundTransparency=1
PopupText.TextWrapped=true; PopupText.Font=Enum.Font.SourceSansBold; PopupText.TextSize=18

local ConfirmButton=Instance.new("TextButton",ConfirmPopup)
ConfirmButton.Size=UDim2.new(0,120,0,30); ConfirmButton.Position=UDim2.new(0,30,0.7,0)
ConfirmButton.Text="Confirm"; ConfirmButton.BackgroundColor3=Color3.fromRGB(50,200,50)
local CancelButton=Instance.new("TextButton",ConfirmPopup)
CancelButton.Size=UDim2.new(0,120,0,30); CancelButton.Position=UDim2.new(0,150,0.7,0)
CancelButton.Text="Cancel"; CancelButton.BackgroundColor3=Color3.fromRGB(200,50,50)

ConfirmButton.MouseButton1Click:Connect(function()
    if currentAction then
        if currentAction.action=="Kick" or currentAction.action=="Ban" then
            RE:FireServer(currentAction.action,currentAction.targetPlayer.Name,"Requested by UI")
        elseif currentAction.action=="CopySkin" then
            local targetChar = currentAction.targetPlayer.Character
            if targetChar and player.Character then
                for _,v in pairs(targetChar:GetChildren()) do
                    if v:IsA("Accessory") or v:IsA("Hat") then
                        local clone = v:Clone(); clone.Parent = player.Character
                    elseif v:IsA("Shirt") or v:IsA("Pants") then
                        local clone = v:Clone(); clone.Parent = player.Character
                    elseif v:IsA("BodyColors") then
                        local clone = v:Clone(); clone.Parent = player.Character
                    end
                end
            end
        end
        currentAction=nil; ConfirmPopup.Visible=false
    end
end)
CancelButton.MouseButton1Click:Connect(function() currentAction=nil; ConfirmPopup.Visible=false end)

ACK.OnClientEvent:Connect(function(result)
    if result.success then Toast(result.action.." success: "..result.message, Color3.fromRGB(0,150,50))
    else Toast(result.action.." failed: "..result.message, Color3.fromRGB(200,50,50)) end
end)

local function RefreshPlayerList(filter)
    for _,row in pairs(playerRows) do if row and row.Parent then row:Destroy() end end
    playerRows={}
    for _,p in pairs(Players:GetPlayers()) do
        if p~=player and (not filter or p.Name:lower():find(filter:lower(),1,true)) then
            local row=Instance.new("Frame",ScrollFrame)
            row.Size = UDim2.new(1,0,0,0.08*MainFrame.AbsoluteSize.Y)
            row.BackgroundColor3 = Color3.fromRGB(50,50,50); row.BorderSizePixel = 0

            local nameLabel = Instance.new("TextLabel", row)
            nameLabel.Size = UDim2.new(0.35,0,1,0); nameLabel.Position = UDim2.new(0.01,0,0,0)
            nameLabel.BackgroundTransparency = 1; nameLabel.TextXAlignment = Enum.TextXAlignment.Left
            nameLabel.Text = p.Name
            nameLabel.TextColor3 = (p.UserId==game.CreatorId) and Color3.fromRGB(255,215,0) or Color3.fromRGB(0,191,255)

            local kickBtn = Instance.new("TextButton", row)
            kickBtn.Size = UDim2.new(0.18,0,0.6,0); kickBtn.Position = UDim2.new(0.37,0,0.2,0)
            kickBtn.Text="Kick"; kickBtn.BackgroundColor3=Color3.fromRGB(200,50,50)
            kickBtn.MouseButton1Click:Connect(function()
                currentAction={action="Kick",targetPlayer=p}
                PopupText.Text="Confirm Kick "..p.Name.."?"; ConfirmPopup.Visible=true
            end)

            local banBtn = Instance.new("TextButton", row)
            banBtn.Size = UDim2.new(0.18,0,0.6,0); banBtn.Position = UDim2.new(0.57,0,0.2,0)
            banBtn.Text="Ban"; banBtn.BackgroundColor3=Color3.fromRGB(255,0,0)
            banBtn.MouseButton1Click:Connect(function()
                currentAction={action="Ban",targetPlayer=p}
                PopupText.Text="Confirm Ban "..p.Name.."?"; ConfirmPopup.Visible=true
            end)

            local copyBtn = Instance.new("TextButton", row)
            copyBtn.Size = UDim2.new(0.25,0,0.6,0); copyBtn.Position = UDim2.new(0.77,0,0.2,0)
            copyBtn.Text="Copy Skin"; copyBtn.BackgroundColor3=Color3.fromRGB(0,150,255)
            copyBtn.MouseButton1Click:Connect(function()
                currentAction={action="CopySkin",targetPlayer=p}
                PopupText.Text="Copy Skin from "..p.Name.."?"; ConfirmPopup.Visible=true
            end)

            table.insert(playerRows,row)
        end
    end
end

Players.PlayerAdded:Connect(function() RefreshPlayerList(SearchBox.Text) end)
Players.PlayerRemoving:Connect(function() RefreshPlayerList(SearchBox.Text) end)
SearchBox:GetPropertyChangedSignal("Text"):Connect(function() RefreshPlayerList(SearchBox.Text) end)
RefreshPlayerList()
