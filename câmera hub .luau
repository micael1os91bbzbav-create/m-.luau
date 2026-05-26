--// RAYFIELD
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
	Name = "Sistema Completo",
	LoadingTitle = "Camera Hub",
	LoadingSubtitle = "Rayfield",
	Theme = "Dark"
})

--// SECTIONS
local SectionGuras = Window:CreateTab("Guras", 4483362458)
local SectionCameras = Window:CreateTab("📸 Câmeras", 4483362458)
local SectionPortais = Window:CreateTab("🌀 Portais", 4483362458)
local SectionControles = Window:CreateTab("⚙️ Controles", 4483362458)

--// SERVIÇOS
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local cam = workspace.CurrentCamera

--// VARIÁVEIS CÂMERAS (DO SCRIPT DE AVIÕES)
local cameras = {}
local cameraAtual = 1
local vendoCamera = false
local camerasSelecionadasDeletar = {}
local tamanhoAtualCriacao = 1

--// VARIÁVEIS PORTAIS
local portalAtivo = false
local modoClique = false
local formatoPortal = "Cilindro"
local portaisAtivos = {}
local paresPortais = {}
local numerosDisponiveis = {}
local maiorNumero = 0
local teleportCooldown = {}
local mouse = player:GetMouse()

--// VARIÁVEIS DE SELEÇÃO E EDIÇÃO
local portaisSelecionados = {}

--// AJUSTES DOS PORTAIS
local alturaPortalClique = 3
local tempoTeleporteCooldown = 1
local tamanhoPortal = 6
local distanciaAparicao = 3
local ladoAparicao = "Frente"
local transparenciaPortal = 0.3
local rotacaoPortal = 0
local distanciaDeteccaoPortal = 15

--// VARIÁVEIS DE CONTROLE DO SCRIPT
local scriptAtivado = true
local function salvarEstadoScript()
	writefile("estado_script.txt", tostring(scriptAtivado))
end
local function carregarEstadoScript()
	if isfile("estado_script.txt") then
		local estado = readfile("estado_script.txt")
		return estado == "true"
	end
	return true
end
scriptAtivado = carregarEstadoScript()

local function gerarCores()
	local hue = math.random(0, 360)
	local cor1 = Color3.fromHSV(hue / 360, 0.8, 1)
	local cor2 = Color3.fromHSV(hue / 360, 0.5, 1)
	return cor1, cor2
end

local function obterProximoNumero()
	if #numerosDisponiveis > 0 then
		table.sort(numerosDisponiveis)
		return table.remove(numerosDisponiveis, 1)
	else
		maiorNumero = maiorNumero + 1
		return maiorNumero
	end
end

local function liberarNumero(numero)
	table.insert(numerosDisponiveis, numero)
end

--// ==================== PARTE DAS CÂMERAS (SCRIPT DE AVIÕES) ====================

--// FUNÇÃO PARA ATUALIZAR SELECIONADOS NA LISTA
local function atualizarListaSelecionados()
	local texto = "📷 Câmeras Criadas: "
	if #cameras == 0 then
		texto = texto .. "Nenhuma"
	else
		local lista = {}
		for i = 1, #cameras do
			local selecionado = false
			for _, s in ipairs(camerasSelecionadasDeletar) do
				if s == i then selecionado = true break end
			end
			if selecionado then
				table.insert(lista, "[" .. i .. "]✓")
			else
				table.insert(lista, i)
			end
		end
		texto = texto .. table.concat(lista, ", ")
	end
	camerasCriadasLabel:Set(texto)
end

local infoLabel = SectionCameras:CreateLabel("Câmera: 0 / 0")
local function atualizarInfo()
	infoLabel:Set("Câmera: " .. cameraAtual .. " / " .. #cameras)
end

local camerasCriadasLabel = SectionCameras:CreateLabel("📷 Câmeras Criadas: Nenhuma")

--// FUNÇÃO PROCESSAR SELEÇÃO DE MÚLTIPLAS CÂMERAS (COM ALL)
local function processarSelecaoCameras(texto)
	local selecionados = {}
	local textoUpper = string.upper(texto)
	
	if textoUpper == "ALL" then
		for i = 1, #cameras do
			table.insert(selecionados, i)
		end
	else
		for numero in string.gmatch(texto, "[^%s]+") do
			local num = tonumber(numero)
			if num and num >= 1 and num <= #cameras then
				table.insert(selecionados, num)
			end
		end
	end
	
	local unico = {}
	for _, v in ipairs(selecionados) do
		if not unico[v] then
			unico[v] = true
		end
	end
	
	local resultado = {}
	for k, _ in pairs(unico) do
		table.insert(resultado, k)
	end
	table.sort(resultado)
	
	return resultado
end

--// FUNÇÃO PARA REDIMENSIONAR AVIÃO
local function redimensionarAviao(cameraPart, novaEscala)
	if not cameraPart or not cameraPart.Parent then return end
	local model = cameraPart.Parent
	if not model:IsA("Model") then return end
	
	local escalaAntiga = model:GetAttribute("Escala") or 1
	local fator = novaEscala / escalaAntiga
	
	for _, parte in ipairs(model:GetChildren()) do
		if parte:IsA("Part") then
			parte.Size = parte.Size * fator
			local posRelativa = parte.CFrame.Position - cameraPart.CFrame.Position
			parte.CFrame = CFrame.new(cameraPart.CFrame.Position + (posRelativa * fator)) * (parte.CFrame - parte.CFrame.Position)
		end
	end
	
	model:SetAttribute("Escala", novaEscala)
end

--// FUNÇÃO CRIAR AVIÃO (COM TAMANHO ATUAL)
local function criarAviao(position, tamanho)
	local escala = tamanho or 1
	
	local model = Instance.new("Model")
	model.Name = "Camera3D"
	model.Parent = workspace

	local corpo = Instance.new("Part")
	corpo.Size = Vector3.new(2 * escala, 0.8 * escala, 3 * escala)
	corpo.Material = Enum.Material.SmoothPlastic
	corpo.Color = Color3.fromRGB(245, 245, 245)
	corpo.Anchored = true
	corpo.CanCollide = false
	corpo.CFrame = position
	corpo.Parent = model

	local asa = Instance.new("Part")
	asa.Size = Vector3.new(4 * escala, 0.2 * escala, 1.5 * escala)
	asa.Material = Enum.Material.SmoothPlastic
	asa.Color = Color3.fromRGB(245, 245, 245)
	asa.Anchored = true
	asa.CanCollide = false
	asa.CFrame = corpo.CFrame * CFrame.new(0, 0.1 * escala, 0)
	asa.Parent = model

	local cauda = Instance.new("Part")
	cauda.Size = Vector3.new(0.4 * escala, 1 * escala, 1.2 * escala)
	cauda.Material = Enum.Material.SmoothPlastic
	cauda.Color = Color3.fromRGB(245, 245, 245)
	cauda.Anchored = true
	cauda.CanCollide = false
	cauda.CFrame = corpo.CFrame * CFrame.new(0, 0.6 * escala, -1.4 * escala)
	cauda.Parent = model

	local turbina = Instance.new("Part")
	turbina.Shape = Enum.PartType.Cylinder
	turbina.Size = Vector3.new(0.7 * escala, 0.7 * escala, 1 * escala)
	turbina.Material = Enum.Material.Metal
	turbina.Color = Color3.fromRGB(150, 150, 155)
	turbina.Anchored = true
	turbina.CanCollide = false
	turbina.CFrame = asa.CFrame * CFrame.new(0, -0.2 * escala, 0.5 * escala)
	turbina.Parent = model

	local cockpit = Instance.new("Part")
	cockpit.Shape = Enum.PartType.Cylinder
	cockpit.Size = Vector3.new(1 * escala, 0.6 * escala, 1 * escala)
	cockpit.Material = Enum.Material.Glass
	cockpit.Color = Color3.fromRGB(100, 150, 200)
	cockpit.Transparency = 0.3
	cockpit.Anchored = true
	cockpit.CanCollide = false
	cockpit.CFrame = corpo.CFrame * CFrame.new(0, 0.2 * escala, 1.2 * escala)
	cockpit.Parent = model

	model:SetAttribute("Escala", escala)
	model.PrimaryPart = corpo
	return corpo
end

player.CharacterAdded:Connect(function(char)
	wait(0.5)
	if vendoCamera and #cameras > 0 then
		cam.CameraType = Enum.CameraType.Custom
		cam.CameraSubject = cameras[cameraAtual]
	end
end)

--// BOTÃO CRIAR AVIÃO
SectionGuras:CreateButton({
	Name = "✈️ Criar Avião",
	Callback = function()
		local char = player.Character
		if not char then return end
		local head = char:FindFirstChild("Head")
		if not head then return end
		local cameraPart = criarAviao(head.CFrame * CFrame.new(0, 2.5, -4), tamanhoAtualCriacao)
		table.insert(cameras, cameraPart)
		cameraAtual = #cameras
		atualizarInfo()
		atualizarListaSelecionados()
		Rayfield:Notify({Title = "✅ Avião Criado", Content = "Avião #" .. cameraAtual .. " (tamanho " .. tamanhoAtualCriacao .. "x)", Duration = 3})
	end
})

SectionCameras:CreateLabel("━━━━━━━━━━━━━━━━━━━━")

--// SLIDER PARA DEFINIR TAMANHO DAS PRÓXIMAS CRIAÇÕES
local sliderTamanhoCriacao = SectionCameras:CreateSlider({
	Name = "📏 Tamanho dos Próximos Aviões",
	Range = {0.5, 3},
	Increment = 0.05,
	Suffix = "x",
	CurrentValue = 1,
	Callback = function(value)
		tamanhoAtualCriacao = value
	end
})

SectionCameras:CreateLabel("━━━━━━━━━━━━━━━━━━━━")

--// INPUT SELECIONAR AVIÃO PARA VER (TAMANHO GRANDE)
local inputNumeroCamera = SectionCameras:CreateInput({
	Name = "🔢 Digite o número da câmera",
	PlaceholderText = "Ex: 1, 2, 3...",
	RemoveTextAfterFocusLost = false,
	Width = 300,
	Callback = function(texto)
		local num = tonumber(texto)
		if num and num >= 1 and num <= #cameras then
			cameraAtual = num
			atualizarInfo()
			if vendoCamera then
				cam.CameraSubject = cameras[cameraAtual]
			end
			Rayfield:Notify({Title = "Câmera Selecionada", Content = "Câmera #" .. cameraAtual, Duration = 2})
		else
			Rayfield:Notify({Title = "Erro", Content = "Número inválido! Total: " .. #cameras .. " câmeras", Duration = 2})
		end
	end
})

--// TOGGLE VISÃO
local toggleVisaoCamera = SectionCameras:CreateToggle({
	Name = "👁️ Ativar Visão da Câmera",
	CurrentValue = false,
	Callback = function(value)
		if #cameras == 0 then
			Rayfield:Notify({Title = "Aviso", Content = "Nenhuma câmera criada", Duration = 3})
			toggleVisaoCamera:Set(false)
			return
		end
		vendoCamera = value
		if vendoCamera then
			cam.CameraType = Enum.CameraType.Custom
			cam.CameraSubject = cameras[cameraAtual]
		else
			cam.CameraType = Enum.CameraType.Custom
			local char = player.Character
			if char then
				local humanoid = char:FindFirstChildOfClass("Humanoid")
				if humanoid then
					cam.CameraSubject = humanoid
				end
			end
		end
	end
})

SectionCameras:CreateLabel("━━━━━━━━━━━━━━━━━━━━")

--// INPUT SELECIONAR MÚLTIPLAS CÂMERAS PARA DELETAR (TAMANHO GRANDE)
local inputSelecionarDeletar = SectionCameras:CreateInput({
	Name = "🎯 Selecionar câmeras (ex: 1 2 3 ou ALL)",
	PlaceholderText = "Digite: 1 2 3 4 5 ou ALL",
	RemoveTextAfterFocusLost = false,
	Width = 300,
	Callback = function(texto)
		if texto == "" then return end
		camerasSelecionadasDeletar = processarSelecaoCameras(texto)
		if #camerasSelecionadasDeletar > 0 then
			local msg = ""
			for i, num in ipairs(camerasSelecionadasDeletar) do
				if i <= 5 then
					msg = msg .. num .. " "
				end
			end
			if #camerasSelecionadasDeletar > 5 then msg = msg .. "e mais " .. (#camerasSelecionadasDeletar - 5) .. "..." end
			Rayfield:Notify({Title = "Câmeras Selecionadas", Content = #camerasSelecionadasDeletar .. " câmera(s): " .. msg, Duration = 2})
		else
			Rayfield:Notify({Title = "Aviso", Content = "Nenhuma câmera válida! Total: " .. #cameras, Duration = 2})
		end
		atualizarListaSelecionados()
	end
})

--// SLIDER AJUSTAR TAMANHO DAS CÂMERAS SELECIONADAS
local sliderTamanhoMultiplo = SectionCameras:CreateSlider({
	Name = "📏 Ajustar Tamanho das Câmeras Selecionadas",
	Range = {0.5, 3},
	Increment = 0.05,
	Suffix = "x",
	CurrentValue = 1,
	Callback = function(value)
		if #camerasSelecionadasDeletar == 0 then
			return
		end
		for _, num in ipairs(camerasSelecionadasDeletar) do
			if cameras[num] then
				redimensionarAviao(cameras[num], value)
			end
		end
		Rayfield:Notify({Title = "📏 Tamanho Ajustado", Content = "Para " .. #camerasSelecionadasDeletar .. " câmera(s): " .. value .. "x", Duration = 1})
	end
})

--// BOTÃO DELETAR CÂMERAS SELECIONADAS
SectionCameras:CreateButton({
	Name = "🗑️ DELETAR Câmeras Selecionadas",
	Callback = function()
		if #camerasSelecionadasDeletar == 0 then
			Rayfield:Notify({Title = "Aviso", Content = "Selecione as câmeras primeiro!", Duration = 2})
			return
		end
		
		local removidos = {}
		table.sort(camerasSelecionadasDeletar, function(a,b) return a > b end)
		
		for _, num in ipairs(camerasSelecionadasDeletar) do
			if cameras[num] and cameras[num].Parent then
				table.insert(removidos, num)
				cameras[num].Parent:Destroy()
				table.remove(cameras, num)
			end
		end
		
		if cameraAtual > #cameras then cameraAtual = math.max(1, #cameras) end
		camerasSelecionadasDeletar = {}
		
		if vendoCamera then
			if #cameras > 0 then
				cam.CameraSubject = cameras[cameraAtual]
			else
				vendoCamera = false
				toggleVisaoCamera:Set(false)
				cam.CameraType = Enum.CameraType.Custom
				local char = player.Character
				if char then
					local humanoid = char:FindFirstChildOfClass("Humanoid")
					if humanoid then cam.CameraSubject = humanoid end
				end
			end
		end
		
		atualizarInfo()
		atualizarListaSelecionados()
		Rayfield:Notify({Title = "🗑️ Câmeras Deletadas", Content = #removidos .. " câmera(s) removida(s)!", Duration = 2})
	end
})

--// BOTÃO DELETAR CÂMERA ATUAL
SectionCameras:CreateButton({
	Name = "🗑️ Deletar Câmera Atual",
	Callback = function()
		if #cameras == 0 then return end
		local numDeletado = cameraAtual
		local cameraPart = cameras[cameraAtual]
		if cameraPart and cameraPart.Parent then cameraPart.Parent:Destroy() end
		table.remove(cameras, cameraAtual)
		if cameraAtual > #cameras then cameraAtual = math.max(1, #cameras) end
		atualizarInfo()
		atualizarListaSelecionados()
		if #cameras == 0 then
			vendoCamera = false
			toggleVisaoCamera:Set(false)
			cam.CameraType = Enum.CameraType.Custom
			local char = player.Character
			if char then
				local humanoid = char:FindFirstChildOfClass("Humanoid")
				if humanoid then cam.CameraSubject = humanoid end
			end
		end
		Rayfield:Notify({Title = "Avião Deletado", Content = "Avião #" .. numDeletado .. " removido", Duration = 2})
	end
})

SectionCameras:CreateLabel("━━━━━━━━━━━━━━━━━━━━")
SectionCameras:CreateLabel("📝 TEXTO PERSONALIZADO")

--// INPUT TEXTO PARA CÂMERA (TAMANHO GRANDE)
local inputTextoCamera = SectionCameras:CreateInput({
	Name = "✏️ Digite o texto para a câmera",
	PlaceholderText = "Ex: Câmera Principal, Entrada...",
	RemoveTextAfterFocusLost = false,
	Width = 300,
	Callback = function(texto) end
})

local camerasSelecionadasParaTexto = {}

--// FUNÇÃO PARA PROCESSAR TEXTO (COM SUPORTE A ALL)
local function processarNumerosCamera(texto)
	local selecionados = {}
	local textoUpper = string.upper(texto)
	
	if textoUpper == "ALL" then
		for i = 1, #cameras do
			table.insert(selecionados, i)
		end
	else
		for parte in string.gmatch(texto, "[^,%s]+") do
			parte = parte:match("^%s*(.-)%s*$")
			if string.find(parte, "-") then
				local inicio, fim = string.match(parte, "(%d+)%-(%d+)")
				if inicio and fim then
					inicio, fim = tonumber(inicio), tonumber(fim)
					for i = inicio, fim do 
						if i >= 1 and i <= #cameras then
							table.insert(selecionados, i) 
						end
					end
				end
			else
				local num = tonumber(parte)
				if num and num >= 1 and num <= #cameras then 
					table.insert(selecionados, num) 
				end
			end
		end
	end
	
	local unico = {}
	for _, v in ipairs(selecionados) do
		if not unico[v] then
			unico[v] = true
		end
	end
	
	local resultado = {}
	for k, _ in pairs(unico) do
		table.insert(resultado, k)
	end
	table.sort(resultado)
	
	return resultado
end

--// INPUT SELECIONAR CÂMERAS PARA TEXTO (TAMANHO GRANDE)
local inputSelecionarCamerasTexto = SectionCameras:CreateInput({
	Name = "🎯 Selecionar Câmeras para texto (ex: 1 2 3 ou 1-5 ou ALL)",
	PlaceholderText = "Digite: 1 2 3 ou 1-5 ou ALL",
	RemoveTextAfterFocusLost = false,
	Width = 300,
	Callback = function(texto)
		if texto == "" then return end
		camerasSelecionadasParaTexto = processarNumerosCamera(texto)
		if #camerasSelecionadasParaTexto > 0 then
			local msg = ""
			for i, num in ipairs(camerasSelecionadasParaTexto) do
				if i <= 5 then
					msg = msg .. num .. " "
				end
			end
			if #camerasSelecionadasParaTexto > 5 then msg = msg .. "e mais " .. (#camerasSelecionadasParaTexto - 5) .. "..." end
			Rayfield:Notify({Title = "Câmeras Selecionadas", Content = #camerasSelecionadasParaTexto .. " câmera(s): " .. msg, Duration = 2})
		else
			Rayfield:Notify({Title = "Aviso", Content = "Nenhuma câmera válida! Total: " .. #cameras, Duration = 2})
		end
	end
})

local textosCamerasAtivos = {}

SectionCameras:CreateButton({
	Name = "📌 APLICAR TEXTO nas Câmeras Selecionadas",
	Callback = function()
		local texto = inputTextoCamera.CurrentValue or ""
		if #camerasSelecionadasParaTexto == 0 then
			Rayfield:Notify({Title = "Aviso", Content = "Selecione as câmeras primeiro! Use 1 2 3 ou ALL", Duration = 3})
			return
		end
		if texto == "" then
			Rayfield:Notify({Title = "Aviso", Content = "Digite um texto primeiro!", Duration = 2})
			return
		end
		for _, numCamera in ipairs(camerasSelecionadasParaTexto) do
			if textosCamerasAtivos[numCamera] then
				textosCamerasAtivos[numCamera]:Destroy()
				textosCamerasAtivos[numCamera] = nil
			end
		end
		for _, numCamera in ipairs(camerasSelecionadasParaTexto) do
			local cameraPart = cameras[numCamera]
			if cameraPart and cameraPart.Parent then
				local billboard = cameraPart:FindFirstChild("BillboardGui")
				if not billboard then
					billboard = Instance.new("BillboardGui")
					billboard.Size = UDim2.new(0, 200, 0, 50)
					billboard.Adornee = cameraPart
					billboard.AlwaysOnTop = true
					billboard.StudsOffset = Vector3.new(0, 2, 0)
					billboard.Parent = cameraPart
				end
				for _, child in ipairs(billboard:GetChildren()) do child:Destroy() end
				local container = Instance.new("Frame")
				container.Size = UDim2.new(1, 0, 1, 0)
				container.BackgroundTransparency = 1
				container.Parent = billboard
				local textoNumero = Instance.new("TextLabel")
				textoNumero.Size = UDim2.new(1, 0, 0.4, 0)
				textoNumero.Position = UDim2.new(0, 0, 0, 0)
				textoNumero.BackgroundTransparency = 1
				textoNumero.Text = "✈️ #" .. numCamera
				textoNumero.Font = Enum.Font.GothamBold
				textoNumero.TextSize = 16
				textoNumero.TextColor3 = Color3.fromRGB(255, 255, 255)
				textoNumero.TextStrokeTransparency = 0
				textoNumero.TextStrokeColor3 = Color3.new(0, 0, 0)
				textoNumero.Parent = container
				local textoPersonalizado = Instance.new("TextLabel")
				textoPersonalizado.Size = UDim2.new(1, 0, 0.6, 0)
				textoPersonalizado.Position = UDim2.new(0, 0, 0.35, 0)
				textoPersonalizado.BackgroundTransparency = 1
				textoPersonalizado.Text = texto
				textoPersonalizado.Font = Enum.Font.Gotham
				textoPersonalizado.TextSize = 18
				textoPersonalizado.TextColor3 = Color3.fromRGB(255, 255, 200)
				textoPersonalizado.TextStrokeTransparency = 0.3
				textoPersonalizado.TextStrokeColor3 = Color3.new(0, 0, 0)
				textoPersonalizado.Parent = container
				textosCamerasAtivos[numCamera] = billboard
			end
		end
		Rayfield:Notify({Title = "Texto Aplicado", Content = "Texto adicionado em " .. #camerasSelecionadasParaTexto .. " câmera(s)!", Duration = 2})
	end
})

SectionCameras:CreateButton({
	Name = "🗑️ REMOVER TEXTO das Câmeras Selecionadas",
	Callback = function()
		if #camerasSelecionadasParaTexto == 0 then
			Rayfield:Notify({Title = "Aviso", Content = "Selecione as câmeras primeiro!", Duration = 2})
			return
		end
		local removidos = 0
		for _, numCamera in ipairs(camerasSelecionadasParaTexto) do
			if textosCamerasAtivos[numCamera] then
				textosCamerasAtivos[numCamera]:Destroy()
				textosCamerasAtivos[numCamera] = nil
				removidos = removidos + 1
			end
		end
		Rayfield:Notify({Title = "Textos Removidos", Content = removidos .. " texto(s) removido(s)!", Duration = 2})
	end
})

--// ==================== FIM DA PARTE DAS CÂMERAS ====================

--// ==================== PARTE DOS PORTAIS ====================

--// FUNÇÃO TELEPORTE
local function teleportarJogador(dePortal, paraPortal)
	if not scriptAtivado then return end
	if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then return end
	
	local playerName = player.Name
	local agora = tick()
	
	if teleportCooldown[playerName] and (agora - teleportCooldown[playerName]) < tempoTeleporteCooldown then
		return
	end
	
	teleportCooldown[playerName] = agora
	
	local novaPosicao
	if ladoAparicao == "Frente" then
		novaPosicao = paraPortal.CFrame * CFrame.new(0, 0, -distanciaAparicao)
	elseif ladoAparicao == "Trás" then
		novaPosicao = paraPortal.CFrame * CFrame.new(0, 0, distanciaAparicao)
	elseif ladoAparicao == "Esquerda" then
		novaPosicao = paraPortal.CFrame * CFrame.new(-distanciaAparicao, 0, 0)
	elseif ladoAparicao == "Direita" then
		novaPosicao = paraPortal.CFrame * CFrame.new(distanciaAparicao, 0, 0)
	elseif ladoAparicao == "Cima" then
		novaPosicao = paraPortal.CFrame * CFrame.new(0, distanciaAparicao, 0)
	elseif ladoAparicao == "Baixo" then
		novaPosicao = paraPortal.CFrame * CFrame.new(0, -distanciaAparicao, 0)
	end
	
	local rotacao = paraPortal.CFrame - paraPortal.CFrame.Position
	novaPosicao = CFrame.new(novaPosicao.Position) * rotacao
	
	player.Character:SetPrimaryPartCFrame(novaPosicao)
end

local function criarPortal(posicao, olhandoPara)
	if not player.Character then return end
	local numeroPortal = obterProximoNumero()
	local numeroPar = (numeroPortal % 2 == 1) and numeroPortal + 1 or numeroPortal - 1
	local indicePar = math.ceil(numeroPortal / 2)
	
	if not paresPortais[indicePar] then
		local cor1, cor2 = gerarCores()
		paresPortais[indicePar] = {cor1 = cor1, cor2 = cor2}
	end
	
	local cor = (numeroPortal % 2 == 1) and paresPortais[indicePar].cor1 or paresPortais[indicePar].cor2
	local portal = Instance.new("Part")
	portal.Name = "Portal_" .. numeroPortal
	portal.Anchored = true
	portal.CanCollide = false
	portal.Material = Enum.Material.Neon
	portal.Color = cor
	portal.Transparency = transparenciaPortal
	
	local cframe = CFrame.new(posicao, posicao + olhandoPara) * CFrame.Angles(0, math.rad(rotacaoPortal), 0)
	
	if formatoPortal == "Cilindro" then
		portal.Shape = Enum.PartType.Cylinder
		portal.Size = Vector3.new(0.5, tamanhoPortal, tamanhoPortal)
		portal.CFrame = cframe * CFrame.Angles(0, math.rad(90), 0)
	elseif formatoPortal == "Esfera" then
		portal.Shape = Enum.PartType.Ball
		portal.Size = Vector3.new(tamanhoPortal, tamanhoPortal, tamanhoPortal)
		portal.CFrame = cframe
	elseif formatoPortal == "Retângulo" then
		portal.Shape = Enum.PartType.Block
		portal.Size = Vector3.new(0.5, tamanhoPortal * 1.3, tamanhoPortal * 0.8)
		portal.CFrame = cframe
	elseif formatoPortal == "Quadrado" then
		portal.Shape = Enum.PartType.Block
		portal.Size = Vector3.new(0.5, tamanhoPortal, tamanhoPortal)
		portal.CFrame = cframe
	elseif formatoPortal == "Triângulo" then
		portal.Shape = Enum.PartType.Block
		portal.Size = Vector3.new(0.5, tamanhoPortal, tamanhoPortal)
		portal.CFrame = cframe
		local wedge1 = Instance.new("WedgePart")
		wedge1.Size = Vector3.new(0.5, tamanhoPortal * 0.5, tamanhoPortal)
		wedge1.Material = Enum.Material.Neon
		wedge1.Color = cor
		wedge1.Transparency = transparenciaPortal
		wedge1.Anchored = true
		wedge1.CanCollide = false
		wedge1.CFrame = portal.CFrame * CFrame.new(0, tamanhoPortal * 0.25, 0) * CFrame.Angles(0, 0, math.rad(180))
		wedge1.Parent = portal
	end
	
	portal.Parent = workspace
	
	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.new(0, 100, 0, 100)
	billboard.Adornee = portal
	billboard.AlwaysOnTop = true
	billboard.Parent = portal
	
	local textoNumero = Instance.new("TextLabel")
	textoNumero.Size = UDim2.new(1, 0, 1, 0)
	textoNumero.BackgroundTransparency = 1
	textoNumero.Text = tostring(numeroPortal)
	textoNumero.Font = Enum.Font.GothamBold
	textoNumero.TextSize = 70
	textoNumero.TextColor3 = Color3.new(1, 1, 1)
	textoNumero.TextStrokeTransparency = 0
	textoNumero.TextStrokeColor3 = Color3.new(0, 0, 0)
	textoNumero.Parent = billboard
	
	portaisAtivos[numeroPortal] = portal
	atualizarListaPortais()
	
	Rayfield:Notify({Title = "Portal #" .. numeroPortal .. " Criado", Content = "Teleporta para Portal #" .. numeroPar, Duration = 2})
end

local function processarNumeros(texto)
	local numeros = {}
	for parte in string.gmatch(texto, "[^,]+") do
		parte = parte:match("^%s*(.-)%s*$")
		if string.find(parte, "-") then
			local inicio, fim = string.match(parte, "(%d+)%-(%d+)")
			if inicio and fim then
				inicio, fim = tonumber(inicio), tonumber(fim)
				for i = inicio, fim do table.insert(numeros, i) end
			end
		else
			local num = tonumber(parte)
			if num then table.insert(numeros, num) end
		end
	end
	return numeros
end

local function atualizarAlturaPortaisSelecionados(novaAltura)
	for _, numero in ipairs(portaisSelecionados) do
		local portal = portaisAtivos[numero]
		if portal and portal.Parent then
			portal.Position = Vector3.new(portal.Position.X, portal.Position.Y + novaAltura, portal.Position.Z)
		end
	end
end

local function atualizarTamanhoPortaisSelecionados(novoTamanho)
	for _, numero in ipairs(portaisSelecionados) do
		local portal = portaisAtivos[numero]
		if portal and portal.Parent then
			if portal.Shape == Enum.PartType.Cylinder then
				portal.Size = Vector3.new(0.5, novoTamanho, novoTamanho)
			elseif portal.Shape == Enum.PartType.Ball then
				portal.Size = Vector3.new(novoTamanho, novoTamanho, novoTamanho)
			elseif portal.Shape == Enum.PartType.Block then
				if portal.Size.Y > portal.Size.Z then
					portal.Size = Vector3.new(0.5, novoTamanho * 1.3, novoTamanho * 0.8)
				else
					portal.Size = Vector3.new(0.5, novoTamanho, novoTamanho)
				end
			end
			for _, child in ipairs(portal:GetChildren()) do
				if child:IsA("WedgePart") then
					child.Size = Vector3.new(0.5, novoTamanho * 0.5, novoTamanho)
					child.CFrame = portal.CFrame * CFrame.new(0, novoTamanho * 0.25, 0) * CFrame.Angles(0, 0, math.rad(180))
				end
			end
		end
	end
end

local function atualizarTransparenciaPortaisSelecionados(novaTransparencia)
	for _, numero in ipairs(portaisSelecionados) do
		local portal = portaisAtivos[numero]
		if portal and portal.Parent then
			portal.Transparency = novaTransparencia
			for _, child in ipairs(portal:GetChildren()) do
				if child:IsA("WedgePart") then child.Transparency = novaTransparencia end
			end
		end
	end
end

local function atualizarRotacaoPortaisSelecionados(novaRotacao)
	for _, numero in ipairs(portaisSelecionados) do
		local portal = portaisAtivos[numero]
		if portal and portal.Parent then
			local posAtual = portal.Position
			local novoCFrame = CFrame.new(posAtual) * CFrame.Angles(0, math.rad(novaRotacao), 0)
			if portal.Shape == Enum.PartType.Cylinder then
				portal.CFrame = novoCFrame * CFrame.Angles(0, math.rad(90), 0)
			else
				portal.CFrame = novoCFrame
			end
		end
	end
end

--// IDENTIFICADOR DE PORTAIS CRIADOS EM TEMPO REAL
local portaisCriadosLabel = SectionPortais:CreateLabel("📋 Portais Criados: Nenhum")

local function atualizarListaPortais()
	local numeros = {}
	for num in pairs(portaisAtivos) do
		table.insert(numeros, num)
	end
	table.sort(numeros)
	if #numeros == 0 then
		portaisCriadosLabel:Set("📋 Portais Criados: Nenhum")
	else
		portaisCriadosLabel:Set("📋 Portais Criados: " .. table.concat(numeros, ", "))
	end
end

SectionPortais:CreateLabel("━━━━━━━━━━━━━━━━━━━━")
SectionPortais:CreateLabel("🎯 SELEÇÃO DE PORTAIS")

--// INPUT SELECIONAR PORTAIS (TAMANHO GRANDE)
local inputSelecionarPortais = SectionPortais:CreateInput({
	Name = "Selecionar Portais (ex: 1,2,3 ou 1-5)",
	PlaceholderText = "Digite os números",
	RemoveTextAfterFocusLost = false,
	Width = 300,
	Callback = function(texto)
		portaisSelecionados = processarNumeros(texto)
		if #portaisSelecionados > 0 then
			Rayfield:Notify({Title = "Portais Selecionados", Content = #portaisSelecionados .. " portal(is) selecionado(s)!", Duration = 2})
		end
	end
})

SectionPortais:CreateLabel("━━━━━━━━━━━━━━━━━━━━")
SectionPortais:CreateLabel("🔧 EDITAR PORTAIS SELECIONADOS")

SectionPortais:CreateSlider({
	Name = "📡 Distância de Detecção (Selecionados)",
	Range = {1, 50},
	Increment = 1,
	Suffix = " studs",
	CurrentValue = 15,
	Callback = function(val)
		if #portaisSelecionados == 0 then
			Rayfield:Notify({Title = "Aviso", Content = "Selecione portais primeiro!", Duration = 2})
			return
		end
		distanciaDeteccaoPortal = val
		Rayfield:Notify({Title = "Distância Ajustada", Content = "Detecção: " .. val .. " studs para portais selecionados", Duration = 1.5})
	end
})

SectionPortais:CreateSlider({
	Name = "⬆️ Altura (Selecionados)",
	Range = {-10, 20},
	Increment = 0.5,
	Suffix = " studs",
	CurrentValue = 0,
	Callback = function(val)
		if #portaisSelecionados == 0 then
			Rayfield:Notify({Title = "Aviso", Content = "Selecione portais primeiro!", Duration = 2})
			return
		end
		atualizarAlturaPortaisSelecionados(val - alturaPortalClique)
		alturaPortalClique = val
	end
})

SectionPortais:CreateSlider({
	Name = "📏 Tamanho (Selecionados)",
	Range = {2, 20},
	Increment = 0.5,
	Suffix = " studs",
	CurrentValue = 6,
	Callback = function(val)
		if #portaisSelecionados == 0 then
			Rayfield:Notify({Title = "Aviso", Content = "Selecione portais primeiro!", Duration = 2})
			return
		end
		tamanhoPortal = val
		atualizarTamanhoPortaisSelecionados(val)
	end
})

SectionPortais:CreateSlider({
	Name = "👻 Transparência (Selecionados)",
	Range = {0, 1},
	Increment = 0.05,
	Suffix = "",
	CurrentValue = 0.3,
	Callback = function(val)
		if #portaisSelecionados == 0 then
			Rayfield:Notify({Title = "Aviso", Content = "Selecione portais primeiro!", Duration = 2})
			return
		end
		transparenciaPortal = val
		atualizarTransparenciaPortaisSelecionados(val)
	end
})

SectionPortais:CreateSlider({
	Name = "🔄 Rotação (Selecionados)",
	Range = {0, 360},
	Increment = 5,
	Suffix = "°",
	CurrentValue = 0,
	Callback = function(val)
		if #portaisSelecionados == 0 then
			Rayfield:Notify({Title = "Aviso", Content = "Selecione portais primeiro!", Duration = 2})
			return
		end
		rotacaoPortal = val
		atualizarRotacaoPortaisSelecionados(val)
	end
})

--// TEXTO PERSONALIZADO NOS PORTAIS
SectionPortais:CreateLabel("━━━━━━━━━━━━━━━━━━━━")
SectionPortais:CreateLabel("📝 TEXTO PERSONALIZADO")

--// INPUT TEXTO PARA PORTAL (TAMANHO GRANDE)
local inputTextoPortal = SectionPortais:CreateInput({
	Name = "✏️ Digite o texto para o portal",
	PlaceholderText = "Ex: Entrada, Saída, Cuidado...",
	RemoveTextAfterFocusLost = false,
	Width = 300,
	Callback = function(texto) end
})

SectionPortais:CreateButton({
	Name = "📌 APLICAR TEXTO nos Portais Selecionados",
	Callback = function()
		local texto = inputTextoPortal.CurrentValue or ""
		if #portaisSelecionados == 0 then
			Rayfield:Notify({Title = "Aviso", Content = "Selecione portais primeiro!", Duration = 2})
			return
		end
		if texto == "" then
			Rayfield:Notify({Title = "Aviso", Content = "Digite um texto primeiro!", Duration = 2})
			return
		end
		
		for _, numero in ipairs(portaisSelecionados) do
			local portal = portaisAtivos[numero]
			if portal and portal.Parent then
				local billboard = portal:FindFirstChild("BillboardGui")
				if not billboard then
					billboard = Instance.new("BillboardGui")
					billboard.Size = UDim2.new(0, 150, 0, 150)
					billboard.Adornee = portal
					billboard.AlwaysOnTop = true
					billboard.Parent = portal
				end
				
				for _, child in ipairs(billboard:GetChildren()) do
					child:Destroy()
				end
				
				local container = Instance.new("Frame")
				container.Size = UDim2.new(1, 0, 1, 0)
				container.BackgroundTransparency = 1
				container.Parent = billboard
				
				local textoNumero = Instance.new("TextLabel")
				textoNumero.Size = UDim2.new(1, 0, 0.5, 0)
				textoNumero.Position = UDim2.new(0, 0, 0, 0)
				textoNumero.BackgroundTransparency = 1
				textoNumero.Text = tostring(numero)
				textoNumero.Font = Enum.Font.GothamBold
				textoNumero.TextSize = 70
				textoNumero.TextColor3 = Color3.new(1, 1, 1)
				textoNumero.TextStrokeTransparency = 0
				textoNumero.TextStrokeColor3 = Color3.new(0, 0, 0)
				textoNumero.Parent = container
				
				local textoPersonalizado = Instance.new("TextLabel")
				textoPersonalizado.Size = UDim2.new(1, 0, 0.4, 0)
				textoPersonalizado.Position = UDim2.new(0, 0, 0.60, 0)
				textoPersonalizado.BackgroundTransparency = 1
				textoPersonalizado.Text = texto
				textoPersonalizado.Font = Enum.Font.Gotham
				textoPersonalizado.TextSize = 30
				textoPersonalizado.TextColor3 = Color3.fromRGB(255, 255, 200)
				textoPersonalizado.TextStrokeTransparency = 0.3
				textoPersonalizado.TextStrokeColor3 = Color3.new(0, 0, 0)
				textoPersonalizado.Parent = container
			end
		end
		
		Rayfield:Notify({Title = "Texto Aplicado", Content = "Texto adicionado abaixo do número em " .. #portaisSelecionados .. " portal(is)", Duration = 2})
	end
})

SectionPortais:CreateSlider({
	Name = "📍 Distância de Aparição",
	Range = {1, 15},
	Increment = 0.5,
	Suffix = " studs",
	CurrentValue = 3,
	Callback = function(val)
		distanciaAparicao = val
		Rayfield:Notify({Title = "Distância Ajustada", Content = "Aparecerá a " .. val .. " studs", Duration = 1.5})
	end
})

SectionPortais:CreateDropdown({
	Name = "🧭 Lado de Aparição",
	Options = {"Esquerda", "Direita", "Frente", "Trás", "Cima", "Baixo"},
	CurrentOption = {"Esquerda"},
	MultipleOptions = false,
	Callback = function(option)
		local opcaoSelecionada = option[1]
		if opcaoSelecionada == "Esquerda" then
			ladoAparicao = "Frente"
		elseif opcaoSelecionada == "Direita" then
			ladoAparicao = "Trás"
		elseif opcaoSelecionada == "Frente" then
			ladoAparicao = "Esquerda"
		elseif opcaoSelecionada == "Trás" then
			ladoAparicao = "Direita"
		else
			ladoAparicao = opcaoSelecionada
		end
		Rayfield:Notify({Title = "Lado Alterado", Content = "Aparição: " .. opcaoSelecionada, Duration = 2})
	end
})

SectionPortais:CreateSlider({
	Name = "⏱️ Cooldown de Teleporte",
	Range = {0, 10},
	Increment = 0.5,
	Suffix = " seg",
	CurrentValue = 1,
	Callback = function(val)
		tempoTeleporteCooldown = val
		Rayfield:Notify({Title = "Cooldown Ajustado", Content = val .. " segundos entre teleportes", Duration = 1.5})
	end
})

SectionPortais:CreateLabel("━━━━━━━━━━━━━━━━━━━━")
SectionPortais:CreateLabel("➕ CRIAR NOVOS PORTAIS")

SectionPortais:CreateToggle({
	Name = "🎯 Portal na Frente (4 studs)",
	CurrentValue = false,
	Callback = function(value)
		portalAtivo = value
		if value then modoClique = false end
	end
})

SectionPortais:CreateToggle({
	Name = "🖱️ Portal no Clique",
	CurrentValue = false,
	Callback = function(value)
		modoClique = value
		if value then portalAtivo = false end
	end
})

SectionPortais:CreateSlider({
	Name = "⬆️ Altura do Portal (Modo Clique)",
	Range = {0, 20},
	Increment = 0.5,
	Suffix = " studs",
	CurrentValue = 3,
	Callback = function(val)
		alturaPortalClique = val
		Rayfield:Notify({Title = "Altura Ajustada", Content = "Portal será criado a " .. val .. " studs do chão", Duration = 1.5})
	end
})

SectionPortais:CreateDropdown({
	Name = "🔷 Formato do Portal",
	Options = {"Cilindro", "Esfera", "Retângulo", "Quadrado", "Triângulo"},
	CurrentOption = {"Cilindro"},
	MultipleOptions = false,
	Callback = function(option)
		formatoPortal = option[1]
		Rayfield:Notify({Title = "Formato Alterado", Content = "Portal: " .. formatoPortal, Duration = 2})
	end
})

SectionPortais:CreateLabel("━━━━━━━━━━━━━━━━━━━━")
SectionPortais:CreateLabel("🗑️ DELETAR PORTAIS")

--// INPUT DELETAR PORTAIS (TAMANHO GRANDE)
local inputDeletarPortais = SectionPortais:CreateInput({
	Name = "Digite os números (ex: 1,2,3,5)",
	PlaceholderText = "1,2,3 ou 1-5",
	RemoveTextAfterFocusLost = false,
	Width = 300,
	Callback = function(texto) end
})

SectionPortais:CreateButton({
	Name = "🗑️ DELETAR Portais Selecionados",
	Callback = function()
		local texto = inputDeletarPortais.CurrentValue or ""
		if texto == "" then
			Rayfield:Notify({Title = "Erro", Content = "Digite os números dos portais!", Duration = 3})
			return
		end
		local portaisDeletados = 0
		local numerosParaDeletar = processarNumeros(texto)
		for _, num in ipairs(numerosParaDeletar) do
			if portaisAtivos[num] then
				portaisAtivos[num]:Destroy()
				portaisAtivos[num] = nil
				liberarNumero(num)
				portaisDeletados = portaisDeletados + 1
			end
		end
		atualizarListaPortais()
		if portaisDeletados > 0 then
			Rayfield:Notify({Title = "Portais Deletados", Content = portaisDeletados .. " portal(is) removido(s)!", Duration = 3})
		else
			Rayfield:Notify({Title = "Aviso", Content = "Nenhum portal encontrado", Duration = 3})
		end
	end
})

SectionPortais:CreateButton({
	Name = "🗑️ DELETAR Todos os Portais",
	Callback = function()
		for _, portal in pairs(portaisAtivos) do portal:Destroy() end
		portaisAtivos = {}
		paresPortais = {}
		numerosDisponiveis = {}
		maiorNumero = 0
		teleportCooldown = {}
		portaisSelecionados = {}
		atualizarListaPortais()
		Rayfield:Notify({Title = "Portais", Content = "Todos os portais deletados!", Duration = 3})
	end
})

SectionPortais:CreateLabel("Info: 1↔2 | 3↔4 | 5↔6 | 7↔8...")

--// ABA CONTROLES
SectionControles:CreateLabel("⚙️ GERENCIAMENTO DO SCRIPT")

SectionControles:CreateToggle({
	Name = "✅ Script Ativado",
	CurrentValue = scriptAtivado,
	Callback = function(value)
		scriptAtivado = value
		salvarEstadoScript()
		if value then
			Rayfield:Notify({Title = "Script Ativado", Content = "O script foi reativado!", Duration = 3})
		else
			Rayfield:Notify({Title = "Script Desativado", Content = "O script foi desativado temporariamente.", Duration = 3})
		end
	end
})

SectionControles:CreateButton({
	Name = "🔄 Resetar Cooldown dos Portais",
	Callback = function()
		teleportCooldown = {}
		Rayfield:Notify({Title = "✅ Cooldown Resetado", Content = "Agora os portais devem funcionar novamente!", Duration = 3})
	end
})

SectionControles:CreateButton({
	Name = "🔄 Trocar de Servidor",
	Callback = function()
		Rayfield:Notify({Title = "Trocando de Servidor", Content = "Procurando novo servidor...", Duration = 3})
		salvarEstadoScript()
		
		local PlaceId = game.PlaceId
		local HttpService = game:GetService("HttpService")
		local serversUrl = "https://games.roblox.com/v1/games/" .. PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
		
		local function encontrarServidor(cursor)
			local url = serversUrl
			if cursor then url = url .. "&cursor=" .. cursor end
			local success, result = pcall(function()
				return game:HttpGet(url)
			end)
			if success then return HttpService:JSONDecode(result) end
			return nil
		end
		
		local servidorEncontrado = nil
		local proximoCursor = nil
		
		repeat
			local dados = encontrarServidor(proximoCursor)
			if dados and dados.data then
				for _, servidor in pairs(dados.data) do
					if servidor.playing < servidor.maxPlayers and servidor.id ~= game.JobId then
						servidorEncontrado = servidor
						break
					end
				end
				proximoCursor = dados.nextPageCursor
			else
				break
			end
		until servidorEncontrado or not proximoCursor
		
		if servidorEncontrado then
			TeleportService:TeleportToPlaceInstance(PlaceId, servidorEncontrado.id, player)
		else
			Rayfield:Notify({Title = "Erro", Content = "Nenhum servidor disponível encontrado", Duration = 3})
		end
	end
})

SectionControles:CreateLabel("━━━━━━━━━━━━━━━━━━━━")
SectionControles:CreateLabel("ℹ️ INFO")
SectionControles:CreateLabel("O script será reativado automaticamente")
SectionControles:CreateLabel("após trocar de servidor")

--// EVENTOS DO MOUSE
mouse.Button1Down:Connect(function()
	if not scriptAtivado then return end
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	if portalAtivo then
		local posicao = (hrp.CFrame * CFrame.new(0, 0, -4)).Position
		local olhando = hrp.CFrame.LookVector
		criarPortal(posicao, olhando)
	elseif modoClique then
		local posicaoBase = mouse.Hit.Position
		local posicaoFinal = Vector3.new(posicaoBase.X, posicaoBase.Y + alturaPortalClique, posicaoBase.Z)
		local olhando = hrp.CFrame.LookVector
		criarPortal(posicaoFinal, olhando)
	end
end)

--// RENDERIZAÇÃO (CÂMERAS)
RunService.RenderStepped:Connect(function()
	if vendoCamera and #cameras > 0 then
		if cam.CameraSubject ~= cameras[cameraAtual] then
			cam.CameraSubject = cameras[cameraAtual]
		end
	end
end)

--// DETECÇÃO DE PORTAIS
RunService.Heartbeat:Connect(function()
	if not scriptAtivado then return end
	if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then return end
	
	local hrp = player.Character.HumanoidRootPart
	local playerPos = hrp.Position
	
	for numeroPortal, portal in pairs(portaisAtivos) do
		if portal and portal.Parent then
			local distancia = (portal.Position - playerPos).Magnitude
			local distanciaUsar = distanciaDeteccaoPortal
			
			local portalSelecionado = false
			for _, numSelecionado in ipairs(portaisSelecionados) do
				if numSelecionado == numeroPortal then
					portalSelecionado = true
					break
				end
			end
			
			if not portalSelecionado then
				distanciaUsar = 3
			end
			
			if distancia <= distanciaUsar then
				local numeroPar = (numeroPortal % 2 == 1) and numeroPortal + 1 or numeroPortal - 1
				local portalDestino = portaisAtivos[numeroPar]
				if portalDestino and portalDestino.Parent then
					teleportarJogador(portal, portalDestino)
				end
			end
		else
			portaisAtivos[numeroPortal] = nil
		end
	end
end)

--// ATUALIZAÇÃO PERIÓDICA
spawn(function()
	while true do
		wait(1)
		atualizarListaPortais()
		atualizarListaSelecionados()
		atualizarInfo()
	end
end)

--// INICIALIZAÇÃO
atualizarListaPortais()
atualizarListaSelecionados()
atualizarInfo()

if scriptAtivado then
	Rayfield:Notify({Title = "✅ Script Carregado", Content = "Sistema Completo ativado!", Duration = 3})
else
	Rayfield:Notify({Title = "⚠️ Script Carregado (Desativado)", Content = "Ative o script na aba Controles", Duration = 3})
end

print("=========================================")
print("✅ SISTEMA COMPLETO CARREGADO!")
print("✈️ Aviões com seleção múltipla e redimensionamento")
print("🌀 Portais com lista em tempo real")
print("🎯 Teleporte corrigido (cooldown por timestamp)")
print("📝 Texto personalizado para aviões e portais")
print("=========================================")
