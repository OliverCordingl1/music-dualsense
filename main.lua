function love.load()
    -- source = love.audio.newSource("assets/songs/carnage.mp3", "stream")
    -- -- love.audio.setEffect("lowCut", {
    -- --     type = "equalizer",
    -- --     lowcut = "400"
    -- -- })

    -- -- source:setEffect("lowCut", true)

    -- source:setFilter({
    --     type = "lowpass",
    --     highgain = 0,
    --     volume = 1
    -- })
    -- source:play()

    soundData = love.sound.newSoundData("assets/songs/without.mp3")
    source = love.audio.newSource(soundData)
    
    sampleRate = soundData:getSampleRate()
    sampleCount = soundData:getSampleCount()
    deltaSample = 1 / sampleRate
    latencySeconds = 0.1
    intensity = 1.5
    -- gLowCut = 500
    -- gHighCut = 3000
    gLowCut = 2500
    gHighCut = 5000
    
    joystick = love.joystick.getJoysticks()[1]

    print(joystick)

    -- joystick:setVibration(1)

    source:play()

end

local function getVolumeAtTime(seconds, lowCutHz, highCutHz)
    -- sampleIndex = math.min(math.floor(sampleRate * seconds + sampleRate * latencySeconds), sampleCount)
    sampleIndex = math.min(math.floor(sampleRate * seconds), sampleCount)

    local window = 512

    local rcLow = 1 / (2 * math.pi * lowCutHz)
    local alphaLow = deltaSample / (rcLow + deltaSample)
    
    local rcHigh = 1 / (2 * math.pi * highCutHz)
    local alphaHigh = deltaSample / (rcHigh + deltaSample)

    local highPassOut = 0
    local lowPassOut = 0
    local prevRaw = 0
    local maxAmp = 0

    for i = sampleIndex, math.min(sampleIndex + window, sampleCount - 1) do
        local raw = soundData:getSample(i, 1)
        
        highPassOut = alphaHigh * (highPassOut + raw - prevRaw)
        lowPassOut = lowPassOut + alphaLow * (highPassOut - lowPassOut)

        maxAmp = math.max(maxAmp, math.abs(lowPassOut))
    end

    return maxAmp
end

function love.update(dt)
    if source:isPlaying() then
        elapsed = source:tell("seconds")
        sample = math.min(getVolumeAtTime(elapsed + dt, gLowCut, gHighCut) * intensity, 1)
        
        joystick:setVibration(sample)
    end
end

function love.draw()
    love.graphics.setColor(1, 1, 1)
    love.graphics.print(elapsed, 400, 300)
    love.graphics.print(sampleIndex, 400, 200)
    love.graphics.print(sample, 400, 100)

    if sample then
        local col = sample / intensity
        
        love.graphics.setColor(col, col, col)
        love.graphics.rectangle("fill", 0, 0, 200, 600)
    end
end


function love.gamepadpressed(js, button)
    if button == "a" then
        if source:isPlaying() then
            print("PAUSE")
            source:pause()
            joystick:setVibration(0)
        else
            print("PLAY")
            source:play()
        end
    elseif button == "y" then
        print("RESTART SONG")

        source:seek(0)
        joystick:setVibration(0)

        if not source:isPlaying() then
            source:play()
        end
    elseif button == "x" then
        print("BACK 5s")

        elapsed = source:tell("seconds")
        source:seek(math.max(elapsed - 5, 0))
    elseif button == "b" then
        print("SKIP 5s")

        elapsed = source:tell("seconds")
        source:seek(math.min(elapsed + 5, source:getDuration()))
    end
end