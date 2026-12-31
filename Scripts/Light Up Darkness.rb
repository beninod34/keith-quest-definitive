def pbLightUpDarkness
  darkness = $game_temp.darkness_sprite
  return if !darkness || darkness.disposed?
  $PokemonGlobal.flashUsed = true
  start_radius = darkness.radius
  duration = 0.7   # seconds
  pbWait(duration) do |delta_t|
    darkness.radius = lerp(start_radius, darkness.radiusMax, duration, delta_t)
  end
  darkness.radius = darkness.radiusMax
end