
-- SIMPLESPY REPLICA 3.0
-- Roblox Studio / ton propre jeu

local P=game:GetService("Players")
local R=game:GetService("ReplicatedStorage")
local U=game:GetService("UserInputService")
local player=P.LocalPlayer
local history={}
local selected="All"
local gui=Instance.new("ScreenGui")
gui.Name="SimpleSpyReplica"
gui.DisplayOrder=9999
gui.ResetOnSpawn=false
gui.Parent=player:WaitForChild("PlayerGui")

local function make(class,props,parent)
    local o=Instance.new(class)
    for k,v in pairs(props) do o[k]=v end
    o.Parent=parent
    return o
end

local colors={
    bg=Color3.fromRGB(25,27,34),
    panel=Color3.fromRGB(38,42,53),
    blue=Color3.fromRGB(80,155,255),
    white=Color3.fromRGB(240,240,245),
    green=Color3.fromRGB(80,205,140),
    red=Color3.fromRGB(240,90,100)
}

local main=make("Frame",{
    Size=UDim2.fromOffset(720,460),
    Position=UDim2.new(.5,-360,.5,-230),
    BackgroundColor3=colors.bg,
    BorderSizePixel=0
},gui)
make("UICorner",{CornerRadius=UDim.new(0,10)},main)

make("TextLabel",{
    Size=UDim2.new(1,-90,0,42),
    Position=UDim2.fromOffset(15,0),
    BackgroundTransparency=1,
    Text="SIMPLESPY REPLICA 3.0",
    TextColor3=colors.blue,
    TextSize=18,
    Font=Enum.Font.GothamBold,
    TextXAlignment=Enum.TextXAlignment.Left
},main)

local close=make("TextButton",{
    Size=UDim2.fromOffset(35,30),
    Position=UDim2.new(1,-45,0,6),
    Text="×",
    TextSize=20,
    BackgroundColor3=colors.red,
    TextColor3=colors.white
},main)
close.MouseButton1Click:Connect(function() gui:Destroy() end)

local bar=make("Frame",{
    Size=UDim2.new(1,-20,0,38),
    Position=UDim2.fromOffset(10,48),
    BackgroundTransparency=1
},main)

local search=make("TextBox",{
    Size=UDim2.new(1,-20,0,34),
    Position=UDim2.fromOffset(10,92),
    BackgroundColor3=colors.panel,
    TextColor3=colors.white,
    PlaceholderText="Search...",
    Text="",
    ClearTextOnFocus=false,
    Font=Enum.Font.Gotham,
    TextSize=13
},main)

local list=make("ScrollingFrame",{
    Size=UDim2.new(.55,-15,1,-155),
    Position=UDim2.fromOffset(10,135),
    BackgroundColor3=colors.panel,
    BorderSizePixel=0,
    ScrollBarThickness=5
},main)

local layout=make("UIListLayout",{
    Padding=UDim.new(0,5)
},list)

local details=make("TextLabel",{
    Size=UDim2.new(.45,-15,1,-155),
    Position=UDim2.new(.55,5,0,135),
    BackgroundColor3=colors.panel,
    TextColor3=colors.white,
    Text="Select an entry to inspect it.",
    TextWrapped=true,
    TextYAlignment=Enum.TextYAlignment.Top,
    TextXAlignment=Enum.TextXAlignment.Left,
    Font=Enum.Font.Code,
    TextSize=12
},main)

local function log(kind,name,args,response,status)
    table.insert(history,1,{
        Type=kind,Name=name,
        Args=tostring(args),
        Response=tostring(response),
        Status=status or "Received",
        Time=os.date("%H:%M:%S")
    })
    if #history>150 then table.remove(history) end
    render()
end

function render()
    for _,v in ipairs(list:GetChildren()) do
        if v:IsA("TextButton") then v:Destroy() end
    end
    local count=0
    for _,e in ipairs(history) do
        local match=selected=="All"
            or selected=="Events" and e.Type=="Event"
            or selected=="Requests" and e.Type=="Request"
        if match and string.find(
            string.lower(e.Name),
            string.lower(search.Text),1,true
        ) then
            count+=1
            local b=make("TextButton",{
                Size=UDim2.new(1,-8,0,38),
                BackgroundColor3=colors.bg,
                TextColor3=colors.white,
                Text=e.Type.." | "..e.Name,
                Font=Enum.Font.Gotham,
                TextSize=12
            },list)
            b.MouseButton1Click:Connect(function()
                details.Text="NAME: "..e.Name..
                    "\nTYPE: "..e.Type..
                    "\nSTATUS: "..e.Status..
                    "\nTIME: "..e.Time..
                    "\n\nARGUMENTS:\n"..e.Args..
                    "\n\nRESPONSE:\n"..e.Response
            end)
        end
    end
    list.CanvasSize=UDim2.fromOffset(0,count*43)
end

local tabs={"All","Events","Requests","Explorer"}
for i,name in ipairs(tabs) do
    local b=make("TextButton",{
        Size=UDim2.fromOffset(105,32),
        Position=UDim2.fromOffset((i-1)*112,2),
        BackgroundColor3=colors.panel,
        TextColor3=colors.white,
        Text=name,
        Font=Enum.Font.GothamBold,
        TextSize=12
    },bar)
    b.MouseButton1Click:Connect(function()
        selected=name
        if name=="Explorer" then
            local output="REMOTE EXPLORER\n"
            for _,v in ipairs(R:GetDescendants()) do
                if v:IsA("RemoteEvent")
                    or v:IsA("RemoteFunction") then
                    output..="\n"..v.ClassName.." | "..v:GetFullName()
                end
            end
            details.Text=output
        end
        render()
    end)
end

search:GetPropertyChangedSignal("Text"):Connect(render)

-- Incoming RemoteEvents
for _,v in ipairs(R:GetDescendants()) do
    if v:IsA("RemoteEvent") then
        v.OnClientEvent:Connect(function(...)
            log("Event",v.Name,table.concat(
                (function()
                    local t={}
                    for i,x in ipairs({...}) do t[i]=tostring(x) end
                    return t
                end)(),", "),"-","Received")
        end)
    end
end

-- Window dragging
local dragging,start,position
main.InputBegan:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 then
        dragging=true
        start=input.Position
        position=main.Position
    end
end)
U.InputChanged:Connect(function(input)
    if dragging and input.UserInputType==Enum.UserInputType.MouseMovement then
        local d=input.Position-start
        main.Position=UDim2.new(
            position.X.Scale,position.X.Offset+d.X,
            position.Y.Scale,position.Y.Offset+d.Y
        )
    end
end)
U.InputEnded:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 then
        dragging=false
    end
end)

render()

-- Pour enregistrer une Request depuis un script de ton jeu :
-- log("Request","GetData","PlayerData",result,"Success")
