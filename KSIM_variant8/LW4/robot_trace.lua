sim = require('sim')

function sysCall_init()
    robot = sim.getObject('/PioneerP3DX')
    motorLeft = sim.getObject('/PioneerP3DX/leftMotor')
    motorRight = sim.getObject('/PioneerP3DX/rightMotor')
    usensors = {}
    detect = {}
    for i = 1, 16 do
        usensors[i] = sim.getObject('/PioneerP3DX/ultrasonicSensor', {index = i - 1})
        detect[i] = 0
    end
    noDetectionDist = 0.5
    maxDetectionDist = 0.2
    braitenbergL = {-0.2, -0.4, -0.6, -0.8, -1, -1.2, -1.4, -1.6, 0, 0, 0, 0, 0, 0, 0, 0}
    braitenbergR = {-1.6, -1.4, -1.2, -1, -0.8, -0.6, -0.4, -0.2, 0, 0, 0, 0, 0, 0, 0, 0}
    v0 = 2
    trail = sim.addDrawingObject(sim.drawing_lines + sim.drawing_cyclic, 4, 0, -1, 20000, {1, 0, 0})
    lastPoint = trailPoint()
end

function trailPoint()
    local p = sim.getObjectPosition(robot, sim.handle_world)
    return {p[1], p[2], 0.01}
end

function drawTrail()
    local point = trailPoint()
    local dx = point[1] - lastPoint[1]
    local dy = point[2] - lastPoint[2]
    if math.sqrt(dx * dx + dy * dy) > 0.02 then
        sim.addDrawingObjectItem(trail, {lastPoint[1], lastPoint[2], lastPoint[3], point[1], point[2], point[3]})
        lastPoint = point
    end
end

function sysCall_actuation()
    for i = 1, 16 do
        local res, dist = sim.readProximitySensor(usensors[i])
        if res > 0 and dist < noDetectionDist then
            if dist < maxDetectionDist then
                dist = maxDetectionDist
            end
            detect[i] = 1 - ((dist - maxDetectionDist) / (noDetectionDist - maxDetectionDist))
        else
            detect[i] = 0
        end
    end
    local vLeft = v0
    local vRight = v0
    for i = 1, 16 do
        vLeft = vLeft + braitenbergL[i] * detect[i]
        vRight = vRight + braitenbergR[i] * detect[i]
    end
    sim.setJointTargetVelocity(motorLeft, vLeft)
    sim.setJointTargetVelocity(motorRight, vRight)
    drawTrail()
end
