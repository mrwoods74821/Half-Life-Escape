

//if ( !IsMounted( "hl1" ) ) then return end

local function AddPlayerModel( name, model )

	list.Set( "PlayerOptionsModel", name, model )
	player_manager.AddValidModel( name, model )
	
end

list.Set( "PlayerOptionsModel", "Skeleton Barney (HLS)", "models/player/hl1/barney_skeleton.mdl" )
player_manager.AddValidModel( "Skeleton Barney (HLS)", "models/player/hl1/barney_skeleton.mdl" )
player_manager.AddValidHands( "Skeleton Barney (HLS)", "models/weapons/c_arms_skelbarnhl1.mdl", 0, "00000000" )

list.Set( "PlayerOptionsModel", "Skeleton Construction (HLS)", "models/player/hl1/construction_skeleton.mdl" )
player_manager.AddValidModel( "Skeleton Construction (HLS)", "models/player/hl1/construction_skeleton.mdl" )
player_manager.AddValidHands( "Skeleton Construction (HLS)", "models/weapons/c_arms_skelbarnhl1.mdl", 2, "00000000" )

list.Set( "PlayerOptionsModel", "Skeleton Gman (HLS)", "models/player/hl1/gman_skeleton.mdl" )
player_manager.AddValidModel( "Skeleton Gman (HLS)", "models/player/hl1/gman_skeleton.mdl" )
player_manager.AddValidHands( "Skeleton Gman (HLS)", "models/weapons/c_arms_skelbarnhl1.mdl", 0, "00000000" )

list.Set( "PlayerOptionsModel", "Skeleton Hgrunt (HLS)", "models/player/hl1/hgrunt_skeleton.mdl" )
player_manager.AddValidModel( "Skeleton Hgrunt (HLS)", "models/player/hl1/hgrunt_skeleton.mdl" )
player_manager.AddValidHands( "Skeleton Hgrunt (HLS)", "models/weapons/c_arms_skeletonhl1.mdl", 0, "00000000" )

list.Set( "PlayerOptionsModel", "Skeleton Holo (HLS)", "models/player/hl1/holo_skeleton.mdl" )
player_manager.AddValidModel( "Skeleton Holo (HLS)", "models/player/hl1/holo_skeleton.mdl" )
player_manager.AddValidHands( "Skeleton Holo (HLS)", "models/weapons/c_arms_hevhl1.mdl", 0, "00000000" )

list.Set( "PlayerOptionsModel", "Skeleton Player (HLS)", "models/player/hl1/player_skeleton.mdl" )
player_manager.AddValidModel( "Skeleton Player (HLS)", "models/player/hl1/player_skeleton.mdl" )
player_manager.AddValidHands( "Skeleton Player (HLS)", "models/weapons/c_arms_hevhl1.mdl", 0, "00000000" )

list.Set( "PlayerOptionsModel", "Skeleton Scientist (HLS)", "models/player/hl1/Scientist_skeleton.mdl" )
player_manager.AddValidModel( "Skeleton Scientist (HLS)", "models/player/hl1/Scientist_skeleton.mdl" )
player_manager.AddValidHands( "Skeleton Scientist (HLS)", "models/weapons/c_arms_skelbarnhl1.mdl", 1, "00000000" )

list.Set( "PlayerOptionsModel", "Cleansuit Skeleton (HLOpFor)", "models/player/Opposing Force/cleansuit_scientist_skeleton.mdl" )
player_manager.AddValidModel( "Cleansuit Skeleton (HLOpFor)", "models/player/Opposing Force/cleansuit_scientist_skeleton.mdl" )
player_manager.AddValidHands( "Cleansuit Skeleton (HLOpFor)", "models/weapons/c_arms_skelbarnhl1.mdl", 1, "00000000" )
