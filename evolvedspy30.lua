
local P=game:GetService("Players").LocalPlayer
local R=game:GetService("ReplicatedStorage")
local H=game:GetService("HttpService")
local U=game:GetService("UserInputService")
local G=Instance.new("ScreenGui")
G.Name="RemoteSpy";G.ResetOnSpawn=false
G.Parent=P:WaitForChild("PlayerGui")

local F=Instance.new("Frame",G)
F.Size=UDim2.fromOffset(650,430)
F.Position=UDim2.new(.5,-325,.5,-215)
F.BackgroundColor3=Color3.fromRGB(19,19,25)

local T=Instance.new("TextLabel",F)
T.Size=UDim2.new(1,0,0,45)
T.BackgroundColor3=Color3.fromRGB(43,25,62)
T.Text=" REMOTESPY | CUSTOM"
T.TextColor3=Color3.fromRGB(210,160,255)
T.Font=Enum.Font.GothamBold
T.TextSize=18

local S=Instance.new("TextBox",F)
S.Size=UDim2.new(1,-30,0,32)
S.Position=UDim2.fromOffset(15,58)
S.PlaceholderText="Search Remote..."
S.Text=""

local L=Instance.new("ScrollingFrame",F)
L.Position=UDim2.fromOffset(15,102)
L.Size=UDim2.new(1,-30,1,-155)
L.BackgroundColor3=Color3.fromRGB(27,27,35)
L.ScrollBarThickness=5

local Y=Instance.new("UIListLayout",L)
Y.Padding=UDim.new(0,5)

local C=Instance.new("TextButton",F)
C.Size=UDim2.fromOffset(120,30)
C.Position=UDim2.new(1,-135,1,-40)
C.Text="Clear History"

local N=Instance.new("TextLabel",F)
N.Size=UDim2.fromOffset(200,30)
N.Position=UDim2.new(0,15,1,-40)
N.BackgroundTransparency=1

local D={}
local W={}
local MAX=200

local function serial(v,d)
 d=d or 0
 if d>4 then return "..." end
 if typeof(v)=="Instance" then return v:GetFullName() end
 if typeof(v)~="table" then return tostring(v) end
 local o={}
 for k,x in pairs(v) do o[tostring(k)]=serial(x,d+1) end
 return o
end

local render

local function log(r,dir,...)
 local a={}
 for _,v in ipairs({...}) do
  table.insert(a,serial(v))
 end
 table.insert(D,1,{
  Name=r.Name,
  Path=r:GetFullName(),
  Type=r.ClassName,
  Direction=dir,
  Arguments=a,
  Time=os.date("%H:%M:%S")
 })
 if #D>MAX then table.remove(D) end
 render()
end

local function details(e)
 local old=G:FindFirstChild("Details")
 if old then old:Destroy() end
 local f=Instance.new("Frame",G)
 f.Name="Details"
 f.Size=UDim2.fromOffset(420,250)
 f.Position=UDim2.new(.5,-210,.5,-125)
 f.BackgroundColor3=Color3.fromRGB(35,27,45)
 local t=Instance.new("TextLabel",f)
 t.Size=UDim2.new(1,-20,1,-45)
 t.Position=UDim2.fromOffset(10,10)
 t.BackgroundTransparency=1
 t.TextColor3=Color3.new(1,1,1)
 t.Font=Enum.Font.Code
 t.TextSize=13
 t.TextWrapped=true
 t.TextXAlignment=Enum.TextXAlignment.Left
 t.TextYAlignment=Enum.TextYAlignment.Top
 t.Text="Remote: "..e.Name.."\nPath: "..e.Path.."\nType: "..e.Type.."\nDirection: "..e.Direction.."\nTime: "..e.Time.."\n\nArguments:\n"..H:JSONEncode(e.Arguments)
 local b=Instance.new("TextButton",f)
 b.Size=UDim2.fromOffset(80,25)
 b.Position=UDim2.new(1,-90,1,-32)
 b.Text="Close"
 b.MouseButton1Click:Connect(function() f:Destroy() end)
end

render=function()
 for _,v in ipairs(L:GetChildren()) do
  if v:IsA("TextButton") then v:Destroy() end
 end
 local n=0
 local q=S.Text:lower()
 for _,e in ipairs(D) do
  if e.Name:lower():find(q,1,true) or e.Path:lower():find(q,1,true) then
   n+=1
   local b=Instance.new("TextButton",L)
   b.Size=UDim2.new(1,-5,0,35)
   b.BackgroundColor3=Color3.fromRGB(45,38,55)
   b.TextColor3=Color3.new(1,1,1)
   b.TextSize=12
   b.Font=Enum.Font.Gotham
   b.TextXAlignment=Enum.TextXAlignment.Left
   b.Text=" ["..e.Time.."] "..e.Direction.." | "..e.Name
   b.MouseButton1Click:Connect(function() details(e) end)
  end
 end
 L.CanvasSize=UDim2.fromOffset(0,n*40+10)
 N.Text="Calls: "..#D
end

local function watch(r)
 if W[r] or not r:IsA("RemoteEvent") then return end
 W[r]=true
 r.OnClientEvent:Connect(function(...)
  log(r,"SERVER -> CLIENT",...)
 end)
end

for _,v in ipairs(R:GetDescendants()) do watch(v) end
R.DescendantAdded:Connect(watch)

S:GetPropertyChangedSignal("Text"):Connect(render)

C.MouseButton1Click:Connect(function()
 table.clear(D)
 render()
end)

local drag,start,pos=false,nil,nil

T.InputBegan:Connect(function(i)
 if i.UserInputType==Enum.UserInputType.MouseButton1 then
  drag=true
  start=i.Position
  pos=F.Position
 end
end)

U.InputChanged:Connect(function(i)
 if drag and i.UserInputType==Enum.UserInputType.MouseMovement then
  local d=i.Position-start
  F.Position=UDim2.new(pos.X.Scale,pos.X.Offset+d.X,pos.Y.Scale,pos.Y.Offset+d.Y)
 end
end)

U.InputEnded:Connect(function(i)
 if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=false end
end)

render()
print("[RemoteSpy] Loaded!")
