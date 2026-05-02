xSound = exports.xsound
activeRadios = {}
Framework = nil

if GetResourceState('es_extended') == 'started' or GetResourceState('es_extended') == 'starting' then
    Framework = 'ESX'
    ESX = exports['es_extended']:getSharedObject()
elseif GetResourceState('qb-core') == 'started' or GetResourceState('qb-core') == 'starting' then
    Framework = 'qb'
    QBCore = exports['qb-core']:GetCoreObject()
else
    print("^0[^1ERROR^0] Check the Server console for infos!^0")
end

RegisterNetEvent('wasabi_boombox:useBoombox')
AddEventHandler('wasabi_boombox:useBoombox', function()
    local ped = PlayerPedId()
    local hash = loadModel('prop_boombox_01')
    local x, y, z = table.unpack(GetOffsetFromEntityInWorldCoords(ped,0.0,3.0,0.5))
    local radio = CreateObjectNoOffset(hash, x, y, z, true, false)
    SetModelAsNoLongerNeeded(hash)
    SetCurrentPedWeapon(ped, `WEAPON_UNARMED`)
    AttachEntityToEntity(radio, ped, GetPedBoneIndex(ped, 57005), 0.32, 0, -0.05, 0.10, 270.0, 60.0, true, true, false, true, 1, true)
    hasBoomBox(radio)
end)

RegisterNetEvent('wasabi_boombox:deleteObj', function(netId)
    if DoesEntityExist(NetToObj(netId)) then
        DeleteObject(NetToObj(netId))
    end
end)

AddEventHandler('wasabi_boombox:pickup', function()
    local ped = PlayerPedId()
    local pedCoords = GetEntityCoords(ped)
    local radio = `prop_boombox_01`
    local closestRadio = GetClosestObjectOfType(pedCoords, 3.0, radio, false)
    if closestRadio == 0 then return end
    local radioCoords = GetEntityCoords(closestRadio)
    local netId = ObjToNet(closestRadio)
    local musicId = 'id_'..netId
    TaskTurnPedToFaceCoord(ped, radioCoords.x, radioCoords.y, radioCoords.z, 2000)
    TaskPlayAnim(ped, "pickup_object", "pickup_low", 8.0, 8.0, -1, 50, 0, false, false, false)
    Wait(1000)
    if xSound:soundExists(musicId) then
        TriggerServerEvent("wasabi_boombox:soundStatus", "stop", musicId, {})
    end
    FreezeEntityPosition(closestRadio, false)
    TriggerServerEvent("wasabi_boombox:deleteObj", netId)
    if activeRadios[netId] then
        activeRadios[netId] = nil
    end 
    TriggerServerEvent('wasabi_boombox:syncActive', activeRadios)
    ClearPedTasks(ped)
end)

RegisterNetEvent('wasabi_boombox:soundStatus')
AddEventHandler('wasabi_boombox:soundStatus', function(type, musicId, data)
    CreateThread(function()
        if type == "position" then
            if xSound:soundExists(musicId) then
                xSound:Position(musicId, data.position)
            end
        end
        if type == "play" then
            TriggerServerEvent('wasabi_boombox:DiscordKnows',data.link)
            xSound:PlayUrlPos(musicId, data.link, data.volume, data.position)
            xSound:Distance(musicId, data.distance)
            xSound:setVolume(musicId, data.volume)
        end

        if type == "volume" then
            xSound:setVolume(musicId, data.volume)
        end

        if type == "stop" then
            xSound:Destroy(musicId)
        end
    end)
end)

AddEventHandler('wasabi_boombox:interact', function()
    local pedCoords = GetEntityCoords(PlayerPedId())
    local radio = GetClosestObjectOfType(pedCoords, 5.0, `prop_boombox_01`, false)
    if radio ~= 0 then
        local netId = ObjToNet(radio)
        local radioCoords = GetEntityCoords(radio)
        interactBoombox(netId, radioCoords)
    end
end)

AddEventHandler('wasabi_boombox:savedSongs', function(radio)
    savedSongsMenu(radio)
end)

AddEventHandler('wasabi_boombox:saveSong', function()
    local input = lib.inputDialog('Save Song', {'Name', 'Youtube Link'})
    if input[1] and input[2] then
        TriggerServerEvent('wasabi_boombox:save', input[1], input[2])
        lib.notify({
            title = 'Success',
            description = 'Song Saved',
            type = 'success'
        })
    else
        lib.notify({
            title = 'Incorrect',
            description = 'You entered incomplete information',
            type = 'error'
        })
    end
end)

AddEventHandler('wasabi_boombox:selectSavedSong', function(data)
    selectSavedSong(data)
end)

AddEventHandler('wasabi_boombox:playSavedSong', function(data)
    local musicId = 'id_'..data.id
    TriggerServerEvent("wasabi_boombox:soundStatus", "play", musicId, { position = activeRadios[data.id].pos, link = data.link, volume = '0.2', distance = 25 })
    activeRadios[data.id].data = {
        playing = true, 
        currentId = 'id_'..PlayerId(),
        link = data.link,
        volume = 0.2,
        distance = 25
    }
    TriggerServerEvent('wasabi_boombox:syncActive', activeRadios)
end)

AddEventHandler('wasabi_boombox:deleteSong', function(data)
	local confirmed = lib.alertDialog({
		header = 'Delete Song',
		content = 'Are you sure you wish to delete song?',
		centered = true,
		cancel = true
	})
	if confirmed == 'confirm' then
		TriggerServerEvent('wasabi_boombox:deleteSong', data)
		lib.notify({
			title = 'Deleted',
			description = 'Song deleted',
			type = 'success'
		})
	else
		lib.notify({
			title = 'Cancelled',
			description = 'You have cancelled your previous action',
			type = 'error'
		})
	end
end)

AddEventHandler('wasabi_boombox:playMenu', function(data)
    local musicId = 'id_'..data.id
    if data.type == 'play' then
        local keyboard = lib.inputDialog('Play Music', {'Youtube URL','Distance (Max 40)', 'Volume (1-100)'})
        if keyboard then
            if keyboard[1] and tonumber(keyboard[2]) and tonumber(keyboard[2]) <= 40 and tonumber(keyboard[3]) and tonumber(keyboard[3]) <= 100 then
                TriggerServerEvent("wasabi_boombox:soundStatus", "play", musicId, { position = activeRadios[data.id].pos, link = keyboard[1], volume = keyboard[3]/100, distance = keyboard[2] })
                activeRadios[data.id].data = {
                    playing = true, 
                    currentId = 'id_'..PlayerId(),
                    link = keyboard[1],
                    volume = keyboard[3]/100,
                    distance = keyboard[2]
                }
                TriggerServerEvent('wasabi_boombox:syncActive', activeRadios)
            end
        end
    elseif data.type == 'stop' then
        TriggerServerEvent("wasabi_boombox:soundStatus", "stop", musicId, {})
        activeRadios[data.id].data = {playing = false}
        TriggerServerEvent('wasabi_boombox:syncActive', activeRadios)
    elseif data.type == 'volume' then
        local keyboard = lib.inputDialog('Change Volume', {'Volume (1-100)'})    
        if keyboard then
            if tonumber(keyboard[1]) and tonumber(keyboard[1]) <= 100 then
                TriggerServerEvent("wasabi_boombox:soundStatus", "volume", musicId, {volume = keyboard[1]/100})
                if activeRadios[data.id] and activeRadios[data.id].data then
                    activeRadios[data.id].data.volume = keyboard[1]/100
                    TriggerServerEvent('wasabi_boombox:syncActive', activeRadios)
                end
            end
        end
    elseif data.type == 'distance' then
        local keyboard = lib.inputDialog('Change Distance', {'Distance (Max 40)'})
        if keyboard then
            if tonumber(keyboard[1]) and tonumber(keyboard[1]) <= 40 then
                TriggerServerEvent("wasabi_boombox:soundStatus", "distance", musicId, {distance = keyboard[1]})
                if activeRadios[data.id] and activeRadios[data.id].data then
                    activeRadios[data.id].data.distance = keyboard[1]
                    TriggerServerEvent('wasabi_boombox:syncActive', activeRadios)
                end
            end
        end
    end
end)

RegisterNetEvent('wasabi_boombox:syncActive')
AddEventHandler('wasabi_boombox:syncActive', function(activeBoxes)
    activeRadios = activeBoxes
    for k, v in pairs(activeRadios) do
        local musicId = 'id_'..k
        if v.data and v.data.playing then
            if not xSound:soundExists(musicId) then
                xSound:PlayUrlPos(musicId, v.data.link, v.data.volume, v.pos)
                xSound:Distance(musicId, v.data.distance)
            end
        end
    end
end)

-- Global Target Registration
CreateThread(function()
    local models = { `prop_boombox_01` }
    local options = {
        {
            event = 'wasabi_boombox:interact',
            icon = 'fas fa-hand-paper',
            label = 'Interact',
            canInteract = function(entity)
                return not IsEntityAttached(entity)
            end
        },
        {
            event = 'wasabi_boombox:pickup',
            icon = 'fas fa-volume-up',
            label = 'Pick Up',
            canInteract = function(entity)
                return not IsEntityAttached(entity)
            end
        }
    }
    
    while Framework == nil do Wait(100) end -- Wait for framework initialization

    if GetResourceState('qtarget') == 'started' then
        exports.qtarget:AddTargetModel(models, {
            options = options,
            job = 'all',
            distance = 1.5
        })
    elseif GetResourceState('qb-target') == 'started' then
        exports['qb-target']:AddTargetModel(models, {
            options = options,
            distance = 1.5
        })
    elseif GetResourceState('ox_target') == 'started' then
        exports.ox_target:addModel(models, options)
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    for k, v in pairs(activeRadios) do
        local musicId = 'id_'..k
        if xSound:soundExists(musicId) then
            xSound:Destroy(musicId)
        end
    end
    local objects = GetGamePool('CObject')
    for _, object in ipairs(objects) do
        if GetEntityModel(object) == `prop_boombox_01` then
            SetEntityAsMissionEntity(object, true, true)
            DeleteObject(object)
        end
    end
end)
    
   