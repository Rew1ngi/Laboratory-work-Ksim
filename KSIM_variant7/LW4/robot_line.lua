sim = require('sim')

function sysCall_init()
    motorLeft = sim.getObject('/PioneerP3DX/leftMotor')
    motorRight = sim.getObject('/PioneerP3DX/rightMotor')
    sensors = {
        sim.getObject('/PioneerP3DX/lineSensorL'),
        sim.getObject('/PioneerP3DX/lineSensorM'),
        sim.getObject('/PioneerP3DX/lineSensorR')
    }
    vFast = 2.5
    vSlow = 0.5
    v0 = 2
    threshold = 0.3
    lastTurn = 0
end

function onLine(sensor)
    local result, packet = sim.readVisionSensor(sensor)
    if result < 0 then
        return false
    end
    return packet[11] < threshold
end

function sysCall_actuation()
    local left = onLine(sensors[1])
    local middle = onLine(sensors[2])
    local right = onLine(sensors[3])
    if left and not right then
        lastTurn = 1
    elseif right and not left then
        lastTurn = -1
    elseif middle then
        lastTurn = 0
    end
    local vLeft = v0
    local vRight = v0
    if lastTurn == 1 then
        vLeft = vSlow
        vRight = vFast
    elseif lastTurn == -1 then
        vLeft = vFast
        vRight = vSlow
    end
    sim.setJointTargetVelocity(motorLeft, vLeft)
    sim.setJointTargetVelocity(motorRight, vRight)
end
