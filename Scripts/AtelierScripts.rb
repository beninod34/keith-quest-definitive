CARPET_CHALLENGE_SWITCH = 112   # ON while the challenge is running

# Carpet Terrain Tag
GameData::TerrainTag.register({
  :id        => :Carpet,
  :id_number => 20,
  :name      => "Carpet"
})

def pbOnCarpet?
  return $game_player.terrain_tag.id == :Carpet
end

EventHandlers.add(:on_player_step_taken, :carpet_challenge,
  proc {
    next if !$game_switches[CARPET_CHALLENGE_SWITCH]
    $game_switches[CARPET_CHALLENGE_SWITCH] = false if !pbOnCarpet?
  }
)

# Debug helper: stand on a tile and call this to see its IDs
def pbShowTileIDs
  x, y = $game_player.x, $game_player.y
  ids = (0..2).map { |l| $game_map.data[x, y, l] }
  pbMessage(_INTL("Layer 1: {1}  Layer 2: {2}  Layer 3: {3}", *ids))
end


#===============================================================================
# Steam install check for arcade machines
#===============================================================================
STEAM_PATHS = [
  "C:/Program Files (x86)/Steam",
  "C:/Program Files/Steam",
  (ENV["ProgramFiles(x86)"].to_s + "/Steam"),
  (ENV["ProgramFiles"].to_s + "/Steam")
]

# Finds every Steam library folder on the PC (cached after the first check)
def pbSteamLibraryFolders
  return $steam_library_folders if $steam_library_folders
  folders = []
  STEAM_PATHS.uniq.each do |steam|
    vdf = steam + "/steamapps/libraryfolders.vdf"
    next if !File.exist?(vdf)
    folders.push(steam)
    File.read(vdf).scan(/"path"\s+"([^"]+)"/) do |m|
      folders.push(m[0].gsub("\\\\", "/"))
    end
  end
  $steam_library_folders = folders.uniq
  return $steam_library_folders
rescue
  $steam_library_folders = []
  return []
end

# Returns true if the Steam game with this app ID is fully installed
def pbSteamGameInstalled?(app_id)
  pbSteamLibraryFolders.each do |folder|
    manifest = "#{folder}/steamapps/appmanifest_#{app_id}.acf"
    next if !File.exist?(manifest)
    flags = File.read(manifest)[/"StateFlags"\s+"(\d+)"/, 1].to_i
    return true if (flags & 4) != 0   # 4 = fully installed
  end
  return false
rescue
  return false
end

# Shows one message if the game is installed, another if not.
# Each message can be a single string or an array of strings (one per box).
def pbArcadeMachine(app_id, has_message, no_has_message)
  msgs = pbSteamGameInstalled?(app_id) ? has_message : no_has_message
  Array(msgs).each { |m| pbMessage(m) }
end