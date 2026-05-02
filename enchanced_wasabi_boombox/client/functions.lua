loadModel = function(model)
    while not HasModelLoaded(model) do Wait(0) RequestModel(model) end
    return model
end


hasBoomBox = function(radio)
    local equipRadio = true
    CreateThread(function()
        if Config.InstructionNotification then
            lib.notify({
                title = 'Instructions',
                description = 'Press E to drop boombox',
                type = 'success'
            })
        end
        while equipRadio do
            Wait(0)
            if IsControlJustReleased(0, 38) then
                equipRadio = false
				DetachEntity(radio)
				PlaceObjectOnGroundProperly(radio)
                FreezeEntityPosition(radio, true)
            end
        end
    end)
end

interactBoombox = function(netId, radioCoords)
    if not activeRadios[netId] then
        activeRadios[netId] = {
            pos = radioCoords,
            data = {
                playing = false
            }
        }
        TriggerServerEvent('wasabi_boombox:syncActive', activeRadios)
    else
        activeRadios[netId].pos = radioCoords
    end
    if not activeRadios[netId].data.playing then
        lib.registerContext({
            id = 'boomboxFirst',
            title = 'Boombox',
            options = {
                {
                    title = 'Play Music',
                    description = 'Play Music On Speaker',
                    arrow = true,
                    event = 'wasabi_boombox:playMenu',
                    args = {type = 'play', id = netId}
                },
                {
                    title = 'Saved Songs',
                    description = 'Songs you previously saved',
                    arrow = true,
                    event = 'wasabi_boombox:savedSongs',
                    args = {id = netId}
                }
            }
        })
        lib.showContext('boomboxFirst')
    else
        lib.registerContext({
            id = 'boomboxSecond',
            title = 'Boombox',
            options = {
                {
                    title = 'Change Music',
                    description = 'Change music on speaker',
                    arrow = true,
                    event = 'wasabi_boombox:playMenu',
                    args = {type = 'play', id = netId}
                },
                {
                    title = 'Saved Songs',
                    description = 'Songs you previously saved',
                    arrow = true,
                    event = 'wasabi_boombox:savedSongs',
                    args = {id = netId}
                },
                {
                    title = 'Stop Music',
                    description = 'Stop music on speaker',
                    arrow = false,
                    event = 'wasabi_boombox:playMenu',
                    args = {type = 'stop', id = netId}
                },
                {
                    title = 'Adjust Volume',
                    description = 'Change volume on speaker',
                    arrow = false,
                    event = 'wasabi_boombox:playMenu',
                    args = {type = 'volume', id = netId}
                },
                {
                    title = 'Change Distance',
                    description = 'Change distance on speaker',
                    arrow = false,
                    event = 'wasabi_boombox:playMenu',
                    args = {type = 'distance', id = netId}
                }
            }
        })
        lib.showContext('boomboxSecond')
    end
end

selectSavedSong = function(data)
    lib.registerContext({
        id = 'selectSavedSong',
        title = 'Manage Song',
        options = {
            {
                title = 'Play Song',
                description = 'Play this song',
                arrow = false,
                event = 'wasabi_boombox:playSavedSong',
                args = data
            },
            {
                title = 'Delete Song',
                description = 'Delete this song',
                arrow = true,
                event = 'wasabi_boombox:deleteSong',
                args = data
            }
        }
    })
    lib.showContext('selectSavedSong')
end

if Framework == "ESX" then
    savedSongsMenu = function(data)
        ESX.TriggerServerCallback('wasabi_boombox:getSavedSongs', function(cb)
            local netId = data.id
            local Options = {
                {
                    title = 'Save A Song',
                    description = 'Save a song to play later',
                    arrow = true,
                    event = 'wasabi_boombox:saveSong',
                    args = {id = netId}
                }
            }
            if cb then
                for i=1, #cb do
                    table.insert(Options, {
                        title = cb[i].label,
                        description = '',
                        arrow = true,
                        event = 'wasabi_boombox:selectSavedSong',
                        args = {id = netId, link = cb[i].link, label = cb[i].label}
                    })
                end
            end
            lib.registerContext({
                id = 'boomboxSaved',
                title = 'Boombox',
                options = Options
            })
            lib.showContext('boomboxSaved')
        end)
    end
elseif Framework == "qb" then
    savedSongsMenu = function(data)
        QBCore.Functions.TriggerCallback('wasabi_boombox:getSavedSongs', function(cb)
            local netId = data.id
            local Options = {
                {
                    title = 'Save A Song',
                    description = 'Save a song to play later',
                    arrow = true,
                    event = 'wasabi_boombox:saveSong',
                    args = {id = netId}
                }
            }
            if cb then
                for i=1, #cb do
                    table.insert(Options, {
                        title = cb[i].label,
                        description = '',
                        arrow = true,
                        event = 'wasabi_boombox:selectSavedSong',
                        args = {id = netId, link = cb[i].link, label = cb[i].label}
                    })
                end
            end
            lib.registerContext({
                id = 'boomboxSaved',
                title = 'Boombox',
                options = Options
            })
            lib.showContext('boomboxSaved')
        end)
    end
end

