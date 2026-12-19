// KFCS 0.8.18 experimental. Kerbin X2, AIR15, 88 deg, VTOL + Dry ACCEL.
// Automatic takeoff, SAS Stability Assist. Start with TCA and Panther off.
// Vertical capture first. HOVER toggles kOS steering. LAND requires HOVER.
// ALT is sea-level metres. Radar includes distance from centre to wheels.
@lazyglobal off.
wait until ship:unpacked.
local startK is time:seconds.
local nextK is 0.
local fileK is "".
local oldModeK is "".
local seqK is 0.
// Mode is a Boolean. Never infer a mode from a missing auxiliary slider.
function independentK {
  parameter engineModK.
  if engineModK:hasfield("KFCS Mode") { return engineModK:getfield("KFCS Mode"). }
  if engineModK:hashiddenfield("KFCS Mode") { return engineModK:gethiddenfield("KFCS Mode"). }
  return false.
}
function modePresentK {
  parameter engineModK.
  return engineModK:hasfield("KFCS Mode") or engineModK:hashiddenfield("KFCS Mode").
}
function limK {
  parameter valK, boundK.
  return max(-boundK,min(boundK,valK)).
}
// Positive descent speed cap in m/s, continuous between radar gates.
function landCapK {
  parameter radarK.
  if radarK<=5 { return 0.32. }
  if radarK<=10 { return 0.32+0.046*(radarK-5). }
  if radarK<=15 { return 0.55+0.09*(radarK-10). }
  if radarK<=30 { return 1+(radarK-15)/15. }
  if radarK<=55 { return 2+0.12*(radarK-30). }
  return 5.
}
local panelK is gui(325).
local titleK is panelK:addlabel("KFCS 0.8.18   |   K-35 X2").
// AG2 uses Close Terminal as a harmless AGX binding. Direct PAW fields on the two tagged VTOL engines only.
local lampK is panelK:addlabel("").
set lampK:style:richtext to true.
set lampK:style:align to "CENTER".
set lampK:style:fontsize to 16.
local hintK is panelK:addlabel("").
set hintK:style:align to "CENTER".
set hintK:style:wordwrap to true.
local modeK is panelK:addlabel("MANUAL").
local accelTargetK is 20.
local speedGuardK is 10.
local dragBiasK is 0.
// CLEAN setpoint is independent of the 100 m/s mechanical transition.
local cleanGoalK is 100.
local cleanRefK is 100.
local cleanFastK is false.
local cleanBackK is "".
local climbTrimK is 0.
local excessVsSecsK is 0.
local cleanPausedK is false.
local cleanCreepK is false.
local resumeAtK is -100.
local recAirK is false.
local autoRecK is false.
local recEntryK is -100.
local recExitK is -100.
local recStableK is 0.
local recReturnK is false.
local doorVsTimeK is 0.
local cleanWaitK is 0.
local cleanPrevK is false.
local cleanTrimK is 0.
local cleanBiasK is 0.
local cleanRowK is panelK:addhbox().
local speed100K is cleanRowK:addbutton("100").
local speed150K is cleanRowK:addbutton("150").
local speed200K is cleanRowK:addbutton("200").
local speed250K is cleanRowK:addbutton("250").
local zPickK is 100.
local zStartGasK is -1.
local fineStepK is false.
local zPauseK is false.
local zPitchHoldK is false.
local zRisePrevK is false.
local zRiseNowK is false.
local zBleedK is false.
local zNameK is "Z100".
local zBaseK is 4.
local zTrimK is 5.38.
local zSlopeK is 0.082.
local zDoneK is false.
local diagLabelK is panelK:addlabel("PITCH --").
local diagLoadedK is addons:available("KFCSPITCH").
local satTimeK is 0.
local satPrevK is false.
local trimRefK is 5.38.
local zeroRunK is false.
local seekK is false.
local zeroLockK is false.
local levelTimeK is 0.
local levelPrevK is false.
local restoreLimitK is 40.
local bestRestoreGapK is 99.
local bestRestoreTwK is 0.
local lockSinceK is 0.
local streakK is 0.
local goodPrevK is false.
local bestZeroK is 0.
local restoreLiftK is false.
local liftReasonK is "".
local idleUntilK is -1.
local wingTimeK is 0.
local nearPrevK is false.
local firstIncK is 0.
local netAccK is 0.
local lastNoseRefK is 0.
local rejoinK is false.
local rejoinAtK is 0.
local rejoinRefK is 0.
local incRunK is false.
local incStepK is 0.
local incCmdK is 0.
local incReadyK is false.
local incOutK is 0.
local sweepK is false.
local legTimeK is 0.
local sweepTimeK is 0.
local sampleRunK is 0.
local aeroSumK is 0.
local sampleSpeedK is 0.
// Independent of the ACCEL speed field and the finite AUTO Z tests.
local cRowK is panelK:addhbox().
local cBtnK is cRowK:addbutton("CRUISE 100").
local cInfoK is cRowK:addlabel("Desde HOVER HOLD").
local cRunK is false.
// Airborne VTOL cycle is independent of PARK, which also requires both Panthers off.
local foldK is "READY".
local foldAtK is 0.
local unfoldK is "".
local foldFaultK is "".
local cleanAtK is 0.
local openDragK is 0.
local relitAtK is -100.
local cleanSecsK is 0.
local cBrakeK is false.
local cStateK is "OFF".
local cTimeK is 0.
local cStableK is 0.
local cPrevK is false.
local cReasonK is "".
local lastCruiseK is "-".
local fuelLabelK is panelK:addlabel("").
local lastCruiseLabelK is panelK:addlabel("Ultimo CR: -").
local cLiftBiasK is 0.
local cruiseEditK is panelK:addhbox().
local cruiseFieldK is cruiseEditK:addtextfield("20").
local setCruiseK is cruiseEditK:addbutton("SET m/s").
local accelBtnK is cruiseEditK:addbutton("ACCEL 20 m/s").
local stopInfoK is panelK:addlabel("").
local returningK is false.
local profileK is "P2".
local panLabelK is panelK:addlabel("").
local panStageK is "OFF".
local pulseStartK is 0.
local panGasK is 0.
local panResultK is "-".
local panPeakK is 0.
local motorAK is 0.
local motorBK is 0.
local lastManualK is ag2.
local prepK is "IDLE".
local prepAtK is 0.
local testOnlyK is false.
local auxOwnedK is false.
local mainModeK is false.
local firstPassK is true.
local pushK is 0.
local auxLabelK is panelK:addlabel("AUX: esperando KFCSAux").
local fanReadK is -1.
local jetReadK is -1.
local auxFaultK is false.
local fanMotorK is 0.
local jetMotorK is 0.
local doorModK is 0.
local nozzleK is 0.
local fanModK is 0.
local jetModK is 0.
local fanFoundK is false.
local jetFoundK is false.
local edgarStateK is "?".
local doorStateK is "?".
local mechK is panelK:addhbox().
local testBtnK is mechK:addbutton("TEST").
local manualVtolBtnK is mechK:addbutton("VTOL MANUAL").
local brakeOwnedK is false.
local brakeOverrideK is false.
local rollGuidedK is false.
local mechLabelK is mechK:addlabel("PARK").
local lastPanK is "".
local previousLampK is "".
local redUntilK is 0.
local infoK is panelK:addlabel("").
local ratesK is panelK:addlabel("").
local powerK is panelK:addlabel("").
local twrLabelK is panelK:addlabel("").
local reserveLabelK is panelK:addlabel("").
local rowK is panelK:addhbox().
local holdK is rowK:addbutton("FIJAR ALT").
local hoverBtnK is rowK:addbutton("HOVER").
local landBtnK is rowK:addbutton("LAND").
local rowTK is panelK:addhbox().
local labelTK is rowTK:addlabel("TO radar m").
local fieldTK is rowTK:addtextfield("150").
local rowAK is panelK:addhbox().
local labelAK is rowAK:addlabel("ALT m ASL").
local fieldAK is rowAK:addtextfield("120").
local applyAK is rowAK:addbutton("SET ALT").
local rowVK is panelK:addhbox().
local labelVK is rowVK:addlabel("VS / TO m/s").
local fieldVK is rowVK:addtextfield("10").
local applyVK is rowVK:addbutton("SET VS").
local rowHK is panelK:addhbox().
local labelHK is rowHK:addlabel("H m/s").
local fieldHK is rowHK:addtextfield("2").
local applyHK is rowHK:addbutton("SET H").
local rowDK is panelK:addhbox().
local labelDK is rowDK:addlabel("HDG").
local fieldDK is rowDK:addtextfield("90").
local applyDK is rowDK:addbutton("SET HDG").
local navLabelK is panelK:addlabel("").
local hMaxK is 2.
local hRefK is v(0,0,0).
local goalYawK is 0.
local turnRateK is 0.
local rollOutUntilK is 0.
local rowMK is panelK:addhbox().
local takeBtnK is rowMK:addbutton("TAKEOFF").
local riseK is false.
local gearClimbK is false.
local spoolK is false.
// AIR15 runway estimates from 66 percent plateau, adjusted after spool-up.
local fanScaleK is 1.
local jetScaleK is 1.
local flatK is 0.
local lastGasK is 0.
local liftCapK is 0.9.
local sinceK is 0.
local lastPitchK is 0.
local basePitchK is 0.
local peakPitchK is 0.
local pendingK is false.
local armTimeK is 0.
local baseAltK is 0.
local baseRadarK is alt:radar.
local airborneK is false.
local prevFanK is 0.
local prevJetK is 0.
local settledK is 0.
local plateauK is 0.
local readyK is false.
local neutralK is 0.
local earlyK is false.
local toStageK is "-".
local speedK is 1.
local manualK is rowMK:addbutton("MANUAL").
local sasBtnK is rowMK:addbutton("A SAS").
local quitK is rowMK:addbutton("SALIR").
local hoverK is false.
local landK is false.
local anchorK is ship:geoposition.
local brakingK is false.
local yawK is 0.
local aimK is ship:facing.
local touchK is 0.
local demandK is 0.
local wingVsRefK is 0.
local wingVsNextK is 0.
local actionK is "".
local msgK is "".
local endMsgK is 0.
local trimK is 0.85.
local gearLabelK is panelK:addlabel("").
local fuelLfK is 0.
local fuelPrevK is -1.
local fuelTimeK is 0.
local burnK is 0.
local flowK is 0.
local emergencyK is false.
local warnedK is false.
local crewSasK is false.
local warpCountK is 0.
local warpUntilK is 0.
local recK is panelK:addlabel("CSV esperando enlace").
// Initial position from screenshot68 at 1728 x 1117. Drag freely after startup.
set panelK:x to 108.
set panelK:y to 54.
panelK:show().
local activeK is false.
local doneK is false.
local targetK is 0.
local rateK is 0.
local rampVsK is 0.
local biasK is 0.
local cmdK is 0.
local manualLiftK is false.
local liftRadarK is 0.
local rescueBrakeK is false.
local rescueK is false.
local levelingK is false.
local priorBankK is 0.
local priorNoseK is 0.
local sampledK is false.
set titleK:style:richtext to true.
local settlingK is false.
local settledTimeK is 0.
local captureStartK is 0.
local lastVerticalK is ship:verticalspeed.
local tripMetersK is 0.
local lastGroundSpeedK is 0.
local wasFlyingK is false.
local slowDueK is 0.
local priorIpuK is 0.
local boostIpuK is false.
local loopPeriodK is 0.
local baseTsK is 0.
local sentTsK is 0.
local tuneTsK is false.
local tsOverrideK is false.
local oscStartK is -1.
local oscRiseK is false.
local oscLowK is 0.
local oscHighK is 0.
local oscPeakK is 0.
local oscSpanK is 0.
local oscPeriodK is 0.
local oscVsK is 0.
local filteredAccK is 0.
local winRowsK is list().
local winStageK is 0.
local winGoodK is 0.
local winAbsK is 0.
local winPassK is false.
local prevK is time:seconds.
local noteK is "Despega en manual. Captura a 10-250 m.".
until doneK {
  local nowK is time:seconds.
  // WARP is the rate index, with zero meaning real time.
  local warpIndexK is warp.
  local blockedK is (activeK or pendingK or prepK<>"IDLE") and warpIndexK>0.
  if blockedK {
    set warp to 0.
    set warpCountK to warpCountK+1.
    set warpUntilK to nowK+4.
  }
  local dtK is max(0.01,min(0.25,nowK-prevK)).
  local gasDtK is max(0,min(0.6,nowK-prevK)).
  local sampleDtK is nowK-prevK.
  set prevK to nowK.
  // Separate spool clock. Do not integrate warp, skipped frames or paused time.
  local spoolDtK is max(0,min(0.65,sampleDtK)).
  if blockedK or sampleDtK>1 { set spoolDtK to 0. }
  local slowUiK is nowK>=slowDueK.
  if slowUiK { set slowDueK to nowK+1.25. }
  local flightStatusK is ship:status.
  local vsK is ship:verticalspeed.
  local verticalAccK is 0.
  local validAccK is sampleDtK>=0.02 and sampleDtK<=1 and not blockedK.
  // The full CLEAN loop sometimes takes 1.02 s. Do not extend warp or ground timing.
  if cleanFastK and not blockedK and sampleDtK>1 and sampleDtK<=1.2 { set validAccK to true. }
  if validAccK { set verticalAccK to (vsK-lastVerticalK)/sampleDtK. }
  if validAccK {
    set filteredAccK to filteredAccK+sampleDtK/(0.65+sampleDtK)*(limK(verticalAccK,4)-filteredAccK).
    if loopPeriodK=0 { set loopPeriodK to sampleDtK. }
    set loopPeriodK to loopPeriodK+sampleDtK/(1.5+sampleDtK)*(sampleDtK-loopPeriodK).
  } else { set filteredAccK to 0. }
  set lastVerticalK to vsK.
  local hsK is ship:groundspeed.
  local hK is alt:radar.
  local aslK is ship:altitude.
  local pilotK is ship:control:pilotmainthrottle.
  local fanOnK is false.
  local jetOnK is false.
  local fanK is 0.
  local jetK is 0.
  local otherLitK is false. local badK is false.
  local fanPctK is 0.
  local jetPctK is 0.
  local panCountK is 0.
  local panOnK is 0.
  local thrustPanAK is 0.
  local thrustPanBK is 0.
  local panALK is -1.
  local panBLK is -1.
  local panAMK is "-".
  local panBMK is "-".
  local agManualK is ag2<>lastManualK.
  set lastManualK to ag2.
  local listK is list().
  list engines in listK.
  for engK in listK {
    if not fanFoundK and engK:name:contains("FuselageLiftFan") and engK:tag="KFCS_FAN_052" {
      set fanMotorK to engK.
      set doorModK to engK:getmodule("ModuleAnimateGeneric").
      set fanModK to engK:getmodule("ModuleEnginesFX").
      set fanFoundK to true.
    }
    if not jetFoundK and engK:name:contains("HeavyVTOL") and engK:tag="KFCS_EDGAR_052" {
      set jetMotorK to engK.
      set nozzleK to engK:getmodule("ModuleControlSurface").
      set jetModK to engK:getmodule("ModuleEnginesFX").
      set jetFoundK to true.
    }
    // A and B follow the engine list, without assuming port/starboard.
    if engK:name:contains("turboJet") {
      set panCountK to panCountK+1.
      if engK:ignition { set panOnK to panOnK+1. }
      local panModeK is "?".
      if engK:multimode {
        if engK:primarymode { set panModeK to "Dry". }
        else { set panModeK to "Wet". }
      }
      if panCountK=1 { set motorAK to engK.
        set thrustPanAK to engK:thrust.
        set panALK to engK:thrustlimit.
        set panAMK to panModeK.
      } else if panCountK=2 { set motorBK to engK.
        set thrustPanBK to engK:thrust.
        set panBLK to engK:thrustlimit.
        set panBMK to panModeK.
      }
    }
    if engK:ignition {
      if engK:name:contains("FuselageLiftFan") {
        set fanOnK to true. set fanK to engK:thrust.
        set fanPctK to engK:thrustlimit.
      } else if engK:name:contains("HeavyVTOL") {
        set jetOnK to true. set jetK to engK:thrust.
        set jetPctK to engK:thrustlimit.
      } else if panStageK="OFF" or not engK:name:contains("turboJet") {
        set badK to true.
        if not engK:name:contains("turboJet") { set otherLitK to true. }
      }
    }
  }
  local panStateK is "OFF".
  if panCountK<>2 { set panStateK to "CHECK". }
  else if panOnK=1 { set panStateK to "SINGLE". }
  else if panAMK<>panBMK or abs(panALK-panBLK)>1 { set panStateK to "CONFIG". }
  else if panOnK=2 {
    set panStateK to "ON".
    if panALK<=0 or panBLK<=0 { set panStateK to "ZERO". }
    else if abs(thrustPanAK-thrustPanBK)>max(2,0.10*(thrustPanAK+thrustPanBK)) { set panStateK to "ASYM". }
  }
  local faultK is "".
  local groundK is flightStatusK = "LANDED" or flightStatusK = "PRELAUNCH".
  local attK is ship:facing.
  local vertK is ship:up:vector.
  local surfaceVelK is ship:velocity:surface.
  local velK is surfaceVelK-vsK*vertK.
  // Body-axis angle of attack relative to surface velocity (still air).
  local aoaValidK is vdot(surfaceVelK,attK:forevector)>3.
  local aoaDegK is 0.
  if aoaValidK {
    set aoaDegK to arctan2(-vdot(surfaceVelK,attK:topvector),vdot(surfaceVelK,attK:forevector)).
  }
  local fpK is 90-vang(attK:forevector,vertK).
  local bankK is arctan2(-vdot(attK:starvector,vertK),vdot(attK:topvector,vertK)).
  // Approximation for the X2 in VTOL configuration, Kerbin runway.
  local weightK is ship:mass*9.81.
  local twK is (fanK+jetK)*cos(fpK)*cos(bankK)/weightK.
  if not activeK { set fanScaleK to 1. set jetScaleK to 1. }
  // Keep the installed lift model available while ignition is deliberately off.
  if foldK<>"READY" and fanFoundK and jetFoundK {
    set fanPctK to fanMotorK:thrustlimit. set jetPctK to jetMotorK:thrustlimit.
  }
  local fanNomK is 1.34*fanPctK.
  local jetNomK is 1.79*jetPctK.
  local fullK is (fanNomK*fanScaleK+jetNomK*jetScaleK)/weightK.
  local estK is 0.90*fullK.
  local ratioK is 0.
  local suggestK is 0.
  if jetK>5 and fanK>5 {
    set ratioK to fanK/jetK.
    // Diagnostic only, never command the limiter.
    set suggestK to jetPctK*ratioK/1.299.
  }
  local dpK is (fpK-lastPitchK)/max(0.01,sampleDtK).
  set lastPitchK to fpK.
  local deltaK is abs(fpK-basePitchK).
  local supportedK is twK>=0.99 and abs(fpK)<6 and abs(bankK)<6.
  local movedK is hK>baseRadarK+0.4 and aslK>baseAltK+0.4 and vsK>0.05.
  if spoolK {
    set peakPitchK to max(peakPitchK,deltaK).
    set airborneK to supportedK and movedK.
    set groundK to not airborneK.
  } else {
    if flightStatusK = "FLYING" { set airborneK to false. }
    if flightStatusK = "PRELAUNCH" and not activeK and hK>5 { set airborneK to true. }
    if groundK and airborneK {
      if hK<=2.1 and abs(vsK)<0.12 and hsK<0.25 { set airborneK to false. }
      else { set groundK to false. }
    }
  }
  // Integrated horizontal track, independent of heading and HOVER anchor.
  if not groundK and wasFlyingK and sampleDtK>0 {
    set tripMetersK to tripMetersK+0.5*(lastGroundSpeedK+hsK)*sampleDtK.
  }
  // Net speed change includes drag. A steady turn at constant speed adds no lead.
  if validAccK and wasFlyingK and not groundK and panStageK="ACCEL" {
    local accAlphaK is sampleDtK/(0.45+sampleDtK).
    set netAccK to netAccK+accAlphaK*(limK((hsK-lastGroundSpeedK)/sampleDtK,5)-netAccK).
  } else { set netAccK to 0. }
  set lastGroundSpeedK to hsK.
  set wasFlyingK to not groundK.
  local pairK is fanFoundK and jetFoundK.
  local parkedK is false.
  local vtolOffK is false.
  local alignedK is false.
  local auxOkK is false.
  local fieldsK is false.
  local modesK is false.
  local bothMainK is false.
  local fanIndK is false.
  local jetIndK is false.
  set fanReadK to -1. set jetReadK to -1.
  local mechOkK is false.
  if pairK {
    set modesK to modePresentK(fanModK) and modePresentK(jetModK).
    if modesK {
      set fanIndK to independentK(fanModK).
      set jetIndK to independentK(jetModK).
      set bothMainK to not fanIndK and not jetIndK.
    }
    set fieldsK to fanModK:hasfield("KFCS AUX") and jetModK:hasfield("KFCS AUX").
    set auxOkK to fieldsK and fanIndK and jetIndK.
    if fieldsK {
      set fanReadK to fanModK:getfield("KFCS AUX").
      set jetReadK to jetModK:getfield("KFCS AUX").
    }
    set doorStateK to "?".
    if doorModK:hasevent("Open") { set doorStateK to "CLOSED". }
    else if doorModK:hasevent("Close") { set doorStateK to "OPEN". }
    set edgarStateK to "?".
    if nozzleK:hasfield("Deploy") {
      if nozzleK:getfield("Deploy") { set edgarStateK to "VTOL". }
      else { set edgarStateK to "FWD". }
    }
    set mechOkK to doorStateK<>"?" and edgarStateK<>"?".
    set vtolOffK to auxOkK and abs(fanReadK)<0.05 and abs(jetReadK)<0.05 and not fanOnK and not jetOnK and fanMotorK:thrust<0.5 and jetMotorK:thrust<0.5.
    set parkedK to doorStateK="CLOSED" and edgarStateK="FWD" and vtolOffK and panOnK=0 and thrustPanAK+thrustPanBK<0.2.
    set alignedK to doorStateK="OPEN" and edgarStateK="VTOL".
    // Detect stock-throttle VTOL after a reload without issuing any control commands.
    if firstPassK and flightStatusK="FLYING" and not activeK and not auxOwnedK and
       bothMainK and alignedK and fanOnK and jetOnK and panCountK=2 and panOnK=0 and not badK {
      set mainModeK to true.
      set actionK to "VTOL_REJOIN".
    }
    // Recover a previous interrupted ground handoff without starting an engine.
    if firstPassK and groundK and modesK and not auxOkK and alignedK and not fanOnK and not jetOnK {
      set mainModeK to true.
    }
    if firstPassK and groundK and not fanOnK and not jetOnK {
      brakes on.
      set auxOwnedK to true.

    }
    set firstPassK to false.
  }
  // Read-only contact telemetry. Unknown contacts never stand in for LANDED.
  local noseWheelK is "?".
  local leftWheelK is "?".
  local rightWheelK is "?".
  local wheelHitsK is 0.
  // Wheel contacts only affect manual liftoff. Skip module scans high in flight.
  if manualLiftK or groundK or hK<15 {
  local gearPartsK is ship:partsnamed("GearSmall").
  if gearPartsK:length=3 {
    for legK in gearPartsK {
      if legK:hasmodule("ModuleWheelBase") {
        local wheelModK is legK:getmodule("ModuleWheelBase").
        local wheelFlagK is "?".
        if wheelModK:hashiddenfield("isGrounded") {
          set wheelFlagK to "0".
          if wheelModK:gethiddenfield("isGrounded") { set wheelFlagK to "1". }
        } else if wheelModK:hasfield("isGrounded") {
          set wheelFlagK to "0".
          if wheelModK:getfield("isGrounded") { set wheelFlagK to "1". }
        }
        if wheelFlagK="1" { set wheelHitsK to wheelHitsK+1. }
        local legSideK is vdot(legK:position,attK:starvector).
        if abs(legSideK)<1 { set noseWheelK to wheelFlagK. }
        else if legSideK<0 { set leftWheelK to wheelFlagK. }
        else { set rightWheelK to wheelFlagK. }
      }
    }
  }
  }
  local wheelTextK is "N"+noseWheelK+" L"+leftWheelK+" R"+rightWheelK.
  if noseWheelK="?" or leftWheelK="?" or rightWheelK="?" { set wheelHitsK to -1. }
  local pk is ship:control:pilotpitch.
  local rk is ship:control:pilotroll.
  local yk is ship:control:pilotyaw.
  set actionK to "".
  set demandK to 0. set wingVsRefK to 0. set wingVsNextK to 0.
  set doneK to quitK:takepress.
  local exitK is manualK:takepress or doneK or agManualK.
  local captureK is holdK:takepress.
  local pressedK is hoverBtnK:takepress. local hbK is pressedK.
  local sasPressK is sasBtnK:takepress.
  local whyK is "".
  if sasPressK and hoverK { set whyK to "BUTTON_SAS". }
  local lbK is landBtnK:takepress.
  local abK is applyAK:takepress.
  local vbK is applyVK:takepress.
  local tbK is takeBtnK:takepress.
  local testPressK is testBtnK:takepress.
  local manualVtolPressK is manualVtolBtnK:takepress.
  local prepReadyK is false.
  local directK is hbK and not activeK and mainModeK.
  local tookGasK is false.
  local releasedBrakeK is false.
  // One-shot manual liftoff. Wheel unloading alone is insufficient.
  if manualLiftK {
    if not mainModeK or activeK or not fanOnK or not jetOnK {
      set manualLiftK to false.
    } else if (flightStatusK="FLYING" and wheelHitsK<=0) or
        (wheelHitsK=0 and hK>liftRadarK+0.35 and vsK>0.15) or
        (wheelHitsK<0 and hK>liftRadarK+1.5 and vsK>0.2) {
      set manualLiftK to false.
      set tripMetersK to 0.
      if brakes { brakes off. set releasedBrakeK to true. }
      set actionK to "MAN_LIFTOFF".
    }
  }
  local vvK is fieldVK:text:replace(",","."):tonumber(99).
  local alertK is "".
  // Read fuel independently of the radio link. Reuse this list for CSV.
  local resourcesK is list().
  list resources in resourcesK.
  set fuelLfK to 0.
  for resLfK in resourcesK {
    if resLfK:name="LiquidFuel" { set fuelLfK to fuelLfK+resLfK:amount. }
  }
  if fuelPrevK<0 or nowK-fuelTimeK>=0.5 {
    if fuelPrevK>=0 {
      set flowK to max(0,(fuelPrevK-fuelLfK)/max(0.01,nowK-fuelTimeK)).
      if burnK=0 { set burnK to flowK. }
      else { set burnK to burnK+0.25*(flowK-burnK). }
      if flowK=0 and burnK<0.005 { set burnK to 0. }
    }
    set fuelPrevK to fuelLfK.
    set fuelTimeK to nowK.
  }
  // X2 hover logs: about 0.16 LF/s light and 0.29 LF/s heavy.
  // Conservative time budget for flare, approach and fast descent.
  // Piecewise interpolation of measured A10, A20 and paired A30 stops.
  // Time vs speed, distance vs speed squared. Keep the older fuel margin.
  local stopSecsK is 1.78*hsK.
  local stopMetersK is 0.899*hsK*hsK.
  if hsK>20.315 {
    set stopSecsK to 31.04+10.5*(hsK-20.315)/(30.7655-20.315).
    set stopMetersK to 291.27+285.40*(hsK^2-20.315^2)/(30.7655^2-20.315^2).
  } else if hsK>10 {
    set stopSecsK to 17.8+13.24*(hsK-10)/10.315.
    set stopMetersK to 89.9+201.37*(hsK^2-100)/(20.315^2-100).
  }
  // Interpolate between measured light (11.8 t) and 400 LF (13.3 t) stops.
  // Limit extrapolation. Estimates do not drive the horizontal controller.
  local massBlendK is max(0,min(1,(ship:mass-11.8)/1.5)).
  local speedBlendK is max(0,min(1,(hsK-20)/10)).
  local massScaleK is massBlendK*min(1,hsK/10).
  set stopMetersK to stopMetersK*(1+massScaleK*(0.095-0.075*speedBlendK)).
  set stopSecsK to stopSecsK*(1+massScaleK*(0.065-0.03*speedBlendK)).
  // Display only. Preserve the larger uncorrected estimate for the LF budget.
  local budgetStopK is stopSecsK.
  local calibratedK is hsK>30 and not brakeOverrideK.
  if calibratedK {
    // Measured remaining distance/time on the 13.19 t automatic airbrake run.
    local interpK is min(1,(hsK-30)/10).
    local distFitK is 508+259*interpK.
    local timeFitK is 40.44+7.48*interpK.
    if hsK>40 {
      set interpK to min(1,(hsK-40)/10).
      set distFitK to 767+335*interpK. set timeFitK to 47.92+7.48*interpK.
    }
    if hsK>50 {
      set interpK to min(1,(hsK-50)/30).
      set distFitK to 1102+911*interpK. set timeFitK to 55.4+14.28*interpK.
    }
    if hsK>80 {
      set interpK to (hsK-80)/10.
      set distFitK to 2013+410*interpK. set timeFitK to 69.68+4.8*interpK.
    }
    local blendStopK is min(1,(hsK-30)/5).
    local massAdjK is limK(ship:mass/13.19-1,0.2).
    set stopMetersK to stopMetersK+blendStopK*(distFitK*(1+massAdjK)-stopMetersK).
    set stopSecsK to stopSecsK+blendStopK*(timeFitK*(1+0.5*massAdjK)-stopSecsK).
  }
  local vtolShareK is 100*twK.
  // Residual vertical force estimate, including the vertical component of Panther thrust.
  local panVerticalK is (thrustPanAK+thrustPanBK)*sin(fpK).
  local aeroForceK is weightK*(1+verticalAccK/9.81-twK)-panVerticalK.
  local aeroPctK is 100*aeroForceK/weightK.
  local aeroValidK is validAccK and activeK and not groundK and not spoolK and fanOnK and jetOnK.
  local vsGainK is 0.066.
  local liftFeedK is 0.
  local planFlowK is max(burnK,0.014*ship:mass).
  local landSecsK is 35+0.85*limK(max(0,hK-5),25)+max(0,hK-30)/5.
  if panStageK="ACCEL" or returningK { set landSecsK to landSecsK+max(max(budgetStopK,stopSecsK),hsK/0.56). }
  local landLfK is planFlowK*landSecsK.
  local triggerLfK is landLfK+20*planFlowK.
  local enduranceK is -1.
  if burnK>0.001 { set enduranceK to floor(fuelLfK/burnK). }
  local lowFuelK is fuelLfK<=triggerLfK+30*planFlowK.
  if not activeK {
    set emergencyK to false.
    set crewSasK to false.
    set warnedK to false.
  }
  if blockedK { set actionK to "WARP_CANCEL". }
  if nowK<warpUntilK { set alertK to "Time warp cancelado: 1x". }
  local newHeadingK is applyDK:takepress.
  if applyHK:takepress {
    local chosenHK is fieldHK:text:replace(",","."):tonumber(-1).
    if chosenHK>=0.5 and chosenHK<=5 {
      set hMaxK to chosenHK.
      set actionK to "SETH".
    } else { set alertK to "H entre 0.5 y 5 m/s". }
  }
  if newHeadingK {
    local chosenDK is fieldDK:text:replace(",","."):tonumber(-1).
    if not hoverK or landK { set alertK to "HDG en HOVER o ACCEL". }
    else if chosenDK<0 or chosenDK>360 { set alertK to "HDG entre 0 y 360". }
    else {
      set goalYawK to mod(chosenDK,360).
      set actionK to "SETHDG".
    }
  }
  // Ground-only stock-throttle handoff. No attitude lock, SAS request or lift command.
  if manualVtolPressK {
    if activeK or pendingK or prepK<>"IDLE" or exitK or tbK or testPressK or captureK {
      set alertK to "VTOL: control ocupado".
    } else if not groundK or hsK>0.5 or abs(vsK)>0.3 {
      set alertK to "VTOL: solo en tierra y quieto".
    } else if pilotK>0.001 { set alertK to "VTOL: gas principal a 0". }
    else if not pairK or not modesK or not mechOkK { set alertK to "Revisar X2 / modo gas". }
    else if badK or panCountK<>2 or panOnK>0 or thrustPanAK+thrustPanBK>0.2 { set alertK to "Panther OFF". }
    else if not fanModK:hasaction("Toggle Independent Throttle") or not jetModK:hasaction("Toggle Independent Throttle") {
      set alertK to "Revisar throttle independiente".
    } else if mainModeK or (alignedK and not fanOnK and not jetOnK and not auxOkK) {
      brakes on.
      if fanOnK { fanMotorK:shutdown(). }
      if jetOnK { jetMotorK:shutdown(). }
      if not fanIndK { fanModK:doaction("Toggle Independent Throttle",true). }
      if not jetIndK { jetModK:doaction("Toggle Independent Throttle",true). }
      set mainModeK to false. set auxOwnedK to true.
      set prepK to "COOL". set prepAtK to nowK. set actionK to "MAN_PARK".
    } else if not parkedK { set alertK to "VTOL: requiere PARK". }
    else {
      brakes on. gear on.
      set auxOwnedK to true. set testOnlyK to false.
      doorModK:doevent("Open"). nozzleK:setfield("Deploy",true).
      set prepK to "M_OPEN". set prepAtK to nowK. set actionK to "MAN_PREP".
    }
  }
  if pendingK {
    set testPressK to false.
    set tbK to false.
    if exitK or not groundK or pilotK>0.01 or hsK>0.5 {
      set pendingK to false. set actionK to "DISARM".
    } else if nowK-armTimeK>2 {
      set pendingK to false. set alertK to "SAS no disponible".
    } else if sas and nowK-armTimeK>=0.3 {
      if sasmode="STABILITYASSIST" or sasmode="STABILITY" {
        set pendingK to false. set tbK to true.
      } else { set sasmode to "STABILITYASSIST". }
    }
  }
  // All preparation stages are non-blocking. Only the ground routine owns ignition.
  if prepK<>"IDLE" {
    set tbK to false. set captureK to false. set testPressK to false.
    local elapsedK is nowK-prepAtK.
    local failPrepK is "".
    if prepK="M_OPEN" or prepK="M_IGN" or prepK="M_MAIN" {
      if groundK { brakes on. }
      if pilotK>0.001 { set failPrepK to "Gas "+round(100*pilotK,1)+"%: esperar LISTO a 0". }
      else if exitK or not groundK or hsK>0.5 or abs(vsK)>0.3 or badK or panOnK>0 {
        set failPrepK to "Cancelado: pista / mando".
      } else if not pairK or not modesK or fanK+jetK>3 {
        set failPrepK to "Revisar modo / empuje".
      } else if prepK<>"M_MAIN" and (not auxOkK or abs(fanReadK)>0.01 or abs(jetReadK)>0.01) {
        set failPrepK to "Revisar AUX / gas cero".
      } else if prepK="M_MAIN" {
        if not alignedK or not fanOnK or not jetOnK { set failPrepK to "Revisar VTOL". }
        else if bothMainK {
          set mainModeK to true. set auxOwnedK to false.
          set manualLiftK to true. set liftRadarK to hK.
          set prepK to "IDLE". set actionK to "MAN_READY".
          set alertK to "LISTO: gas principal / frenos ON".
        } else if elapsedK>2 { set failPrepK to "Fallo gas principal". }
      } else if not auxOkK { set failPrepK to "Revisar AUX". }
      else if prepK="M_OPEN" {
        if fanOnK or jetOnK { set failPrepK to "Motor inesperado". }
        else if elapsedK>=3.5 and alignedK {
          fanMotorK:activate(). jetMotorK:activate().
          set prepK to "M_IGN". set prepAtK to nowK. set actionK to "MAN_IGN".
        } else if elapsedK>8 { set failPrepK to "Puertas / Edgar". }
      } else if not alignedK { set failPrepK to "Revisar deploy". }
      else if fanOnK and jetOnK and elapsedK>=1 {
        fanModK:doaction("Toggle Independent Throttle",true).
        jetModK:doaction("Toggle Independent Throttle",true).
        set prepK to "M_MAIN". set prepAtK to nowK.
      } else if elapsedK>4 { set failPrepK to "Encendido VTOL". }
    } else if not groundK {
      set prepK to "IDLE".
      set alertK to "Fuera de pista - MANUAL".
    } else if prepK="COOL" {
      if pairK and modesK and elapsedK>0.6 and not fanOnK and not jetOnK and pilotK<=0.001 {
        if not fanIndK { fanModK:doaction("Toggle Independent Throttle",true). }
        if not jetIndK { jetModK:doaction("Toggle Independent Throttle",true). }
      }
      if pairK and elapsedK>0.6 {
        if fanOnK { fanMotorK:shutdown(). }
        if jetOnK { jetMotorK:shutdown(). }
      }
      if vtolOffK and elapsedK>0.6 {
        if doorModK:hasevent("Close") { doorModK:doevent("Close"). }
        if edgarStateK="VTOL" { nozzleK:setfield("Deploy",false). }
        set prepK to "STOW". set prepAtK to nowK.
      } else if elapsedK>10 {
        set prepK to "IDLE". set alertK to "Revisar gas VTOL".
      }
    } else if prepK="STOW" {
      if elapsedK>=3 and parkedK {
        set prepK to "IDLE". set actionK to "PARK".
      } else if elapsedK>7 {
        set prepK to "IDLE". set alertK to "Revisar cierre VTOL".
      }
    } else if abs(fpK)>5 or abs(bankK)>5 {
      set failPrepK to "Pendiente P "+round(fpK,1)+" R "+round(bankK,1)+" / max 5".
    } else if exitK or pilotK>0.01 or hsK>0.5 or badK {
      set failPrepK to "MANUAL / pista".
    } else if not auxOkK {
      set failPrepK to "Falta KFCS AUX / modo".
    } else if prepK="DRY" {
      if fanOnK or jetOnK { set failPrepK to "Motor activo en TEST". }
      else if elapsedK>=1 {
        if abs(fanReadK-6)>0.05 or abs(jetReadK-6)>0.05 {
          set failPrepK to "AUX no alcanza 6%".
        } else {
          set prepK to "ZERO". set prepAtK to nowK. set actionK to "AUX_ZERO".
        }
      }
    } else if prepK="ZERO" {
      if fanOnK or jetOnK or not alignedK { set failPrepK to "Revisar motores / deploy". }
      else if elapsedK>=1 {
        if abs(fanReadK)>0.01 or abs(jetReadK)>0.01 {
          set failPrepK to "AUX no vuelve a cero".
        } else if testOnlyK {
          set prepK to "COOL". set prepAtK to nowK.
          set actionK to "TEST_OK". set alertK to "TEST OK - AUX 6% y 0%".
        } else {
          fanMotorK:activate(). jetMotorK:activate().
          set prepK to "IGN". set prepAtK to nowK.
          set actionK to "IGNITION".
        }
      }
    } else if prepK="DEPLOY" {
      if fanOnK or jetOnK { set failPrepK to "Motor activo en TEST". }
      else if elapsedK>=3.5 and alignedK {
        if abs(fanReadK)>0.01 or abs(jetReadK)>0.01 {
          set failPrepK to "AUX inicial no cero".
        } else {
          set prepK to "DRY". set prepAtK to nowK. set actionK to "AUX_DRY_6".
        }
      } else if elapsedK>8 { set failPrepK to "Puertas / Edgar". }
    } else if prepK="IGN" {
      if not alignedK or fanK+jetK>3 or abs(fanReadK)>0.01 or abs(jetReadK)>0.01 { set failPrepK to "Gas cero / deploy". }
      else if fanOnK and jetOnK and elapsedK>=1 {
        set prepK to "PROBE". set prepAtK to nowK.
        set actionK to "AUX_PROBE".
      } else if elapsedK>4 { set failPrepK to "Encendido". }
    } else if prepK="PROBE" {
      if not alignedK or not fanOnK or not jetOnK or fanK+jetK>25 or abs(fanReadK-6)>0.05 or abs(jetReadK-6)>0.05 {
        set failPrepK to "AUX / motores".
      } else if elapsedK>=2 and fanK>1 and jetK>1 {
        set prepK to "IDLE". set prepReadyK to true. set tbK to true.
      } else if elapsedK>4 { set failPrepK to "Sin respuesta AUX". }
    }
    if failPrepK<>"" {
      set actionK to "ABORT_PREP". set alertK to failPrepK.
      if prepK="M_MAIN" and modesK {
        set ship:control:pilotmainthrottle to 0.
        if not fanIndK { fanModK:doaction("Toggle Independent Throttle",true). }
        if not jetIndK { jetModK:doaction("Toggle Independent Throttle",true). }
      }
      set prepK to "COOL". set prepAtK to nowK.
      if fanOnK { fanMotorK:shutdown(). }
      if jetOnK { jetMotorK:shutdown(). }
    }
  }
  local hdgK is mod(360+arctan2(vdot(attK:forevector,heading(90,0):forevector),vdot(attK:forevector,heading(0,0):forevector)),360).
  local wantedPK is 0.
  local wantedBK is 0.
  if spoolK and groundK and supportedK and not earlyK and ((aslK-baseAltK>0.10 and vsK>0.06) or vsK>0.22) {
    set earlyK to true.
    set actionK to "MOTION".
  }
  // Hold through RAMP, STABLE, LIFT and MOTION. Use KFCS liftoff
  // detection because KSP may still report PRELAUNCH above the runway.
  if activeK and (not auxOkK or auxFaultK) {
    set faultK to "Revisar AUX".
    if spoolK and groundK { set exitK to true. }
  }
  if spoolK and groundK and not brakes { brakes on. }
  if spoolK and not groundK {
    brakes off.
    set spoolK to false.
    set biasK to neutralK. set toStageK to "CLIMB".
    set tripMetersK to 0. set actionK to "LIFTOFF".
  }
  local stopK is false.
  local reasonK is "".
  if spoolK and groundK {
    if readyK and not earlyK and cmdK>=liftCapK-0.0001 and abs(cmdK-lastGasK)<0.0001 and abs(fanK-prevFanK)<1.5*spoolDtK and abs(jetK-prevJetK)<1.5*spoolDtK and twK<0.99 {
      set flatK to flatK+spoolDtK.
    } else { set flatK to 0. }
    if abs(bankK)>=6 {
      set reasonK to "ABORT_ROLL".
    } else if (deltaK>=3 and twK<0.94) or abs(fpK)>=6 {
      set reasonK to "ABORT_PITCH".
    } else if flatK>=1.2 {
      set reasonK to "ABORT_TWR".
    } else if exitK or not sas or badK or not fanOnK or not jetOnK or hsK>3 {
      set reasonK to "ABORT_CONFIG".
    } else if nowK-sinceK>65 or ((nowK-sinceK)>5 and (fanK<1 or jetK<1)) {
      set reasonK to "ABORT_THRUST".
    }
    if reasonK<>"" {
      if flightStatusK="FLYING" or (hK>baseRadarK+0.5 and vsK>0.35) {
        set faultK to "TO manual: "+reasonK.
      } else { set stopK to true. }
    }
  } else if activeK and groundK {
    set touchK to touchK+dtK.
    if touchK >= 0.35 { set stopK to true. }
  } else { set touchK to 0. }
  // Test-only low-thrust allowance. Check the last AUX command before writing a new one.
  local takeLiftK is false.
  // Sample the previous control output, alongside the measured response.
  local kosAxisK is -9.
  local kspAxisK is -9.
  if diagLoadedK {
    set kosAxisK to addons:kfcspitch:command.
    set kspAxisK to addons:kfcspitch:applied.
  }
  local axesOkK is abs(kosAxisK)<=1.001 and abs(kspAxisK)<=1.001.
  local noseErrK is lastNoseRefK-fpK.
  local satNowK is axesOkK and hoverK and (abs(kosAxisK)>=0.95 or abs(kspAxisK)>=0.95).
  if satNowK and satPrevK and validAccK { set satTimeK to satTimeK+sampleDtK. }
  else { set satTimeK to 0. }
  set satPrevK to satNowK.
  local wingRunK is (firstIncK=4 or zeroRunK) and incRunK and incReadyK and panStageK="ACCEL".
  local liveAuxK is activeK and hoverK and not groundK and pairK and alignedK and auxOwnedK and auxOkK and
    not auxFaultK and fanOnK and jetOnK and abs(fanReadK-100*cmdK)<=0.06 and abs(jetReadK-100*cmdK)<=0.06.
  local idleOrderK is wingRunK and liveAuxK and cmdK<=0.02.
  if idleOrderK { set idleUntilK to nowK+2.5. }
  if not liveAuxK or (not wingRunK and not returningK) { set idleUntilK to -1. }
  if not idleOrderK and fanK>=1 and jetK>=1 { set idleUntilK to -1. }
  local graceK is liveAuxK and nowK<idleUntilK.
  local wingOnlyK is idleOrderK and cmdK<0.00005 and fanReadK<0.005 and jetReadK<0.005 and fanK+jetK<0.5.
  if wingOnlyK and nearPrevK and validAccK { set wingTimeK to wingTimeK+sampleDtK. }
  else { set wingTimeK to 0. }
  set nearPrevK to wingOnlyK.
  local cyclingK is foldK<>"READY" and cRunK and wingRunK and zeroLockK and activeK and hoverK and not groundK.
  local dryAuxK is pairK and auxOkK and auxOwnedK and not auxFaultK and cmdK<0.00005 and
    abs(fanReadK)<0.005 and abs(jetReadK)<0.005.
  local airManualK is false.
  if not groundK {
    if badK or (not (cyclingK and dryAuxK) and (not fanOnK or not jetOnK or ((fanK<1 or jetK<1) and not graceK))) { set faultK to "Revisa VTOL y Panther OFF". }
    else if flightStatusK <> "FLYING" and not airborneK { set faultK to "Fuera de vuelo". }
    else if not hoverK and not sas and not directK { set faultK to "Activa SAS Stability". }
  }
  // Reserve height for engine lag, current sink and the available vertical thrust.
  // Use real sample time, not the integration clamp. Wrap bank across +/-180.
  local slewAttK is 999.
  if sampledK and sampleDtK>0 and sampleDtK<=1 {
    set slewAttK to max(abs(fpK-priorNoseK),abs(mod(bankK-priorBankK+540,360)-180))/sampleDtK.
  }
  set priorNoseK to fpK. set priorBankK to bankK. set sampledK to true.
  local angleMaxK is max(abs(fpK),abs(bankK)).
  local extendedK is hsK>10 or vsK>10 or vsK< -5 or angleMaxK>10.
  local hoverGateK is "UNAVAILABLE".
  local denyK is "".
  local captureTwrK is fullK*cos(fpK)*cos(bankK).
  local stopLiftK is max(0.1,min(1.2,0.35*9.81*(captureTwrK-1))).
  local minCaptureK is 10.
  local maxCaptureK is 250.
  if mainModeK and not activeK {
    // Allow time for the previous manual thrust to decay, even with a changing lever.
    local projectedSinkK is max(0,-vsK+2.1*9.81*max(0,1-min(twK,pilotK*captureTwrK))).
    local projectedClimbK is max(0,vsK+2.1*9.81*max(0,max(twK,pilotK*captureTwrK)-1)).
    if projectedSinkK>0.1 { set minCaptureK to 10+2.5*projectedSinkK+projectedSinkK^2/(2*stopLiftK). }
    if projectedClimbK>0.1 { set maxCaptureK to 250-2*projectedClimbK-projectedClimbK^2/2.8. }
  }
  if mainModeK and not activeK {
    if extendedK {
      set minCaptureK to minCaptureK+5+max(0,-vsK).
      set maxCaptureK to maxCaptureK-5-max(0,vsK).
    }
    if groundK or hK<10 or hK>250 { set denyK to "Captura a 10-250 m radar". }
    else if faultK<>"" and faultK<>"Activa SAS Stability" { set denyK to faultK. }
    else if not pairK or not bothMainK or not alignedK { set denyK to "Requiere VTOL manual". }
    else if not fanOnK or not jetOnK or panOnK>0 or badK { set denyK to "Revisar motores VTOL". }
    else if pilotK<0.35 or pilotK>0.85 { set denyK to "Gas manual 35-85%". }
    else if warpIndexK>0 or sasPressK or prepK<>"IDLE" { set denyK to "HOVER: 1x y sin otro modo". }
    else if hsK>20 { set denyK to "HOVER: H max 20 m/s". }
    else if vsK>12 or vsK< -8 { set denyK to "HOVER: VS -8 a +12 m/s". }
    else if angleMaxK>30 { set denyK to "Nivelar P/R a +/-30 deg". }
    else if slewAttK>20 { set denyK to "Giro P/R supera 20 deg/s". }
    else if captureTwrK<=1.05 or ((extendedK or minCaptureK>10) and captureTwrK<1.12) {
      set denyK to "HOVER: falta reserva VTOL".
    } else if hK<minCaptureK { set denyK to "Margen: min "+round(minCaptureK,1)+" m". }
    else if hK>maxCaptureK { set denyK to "Reducir ascenso: techo 250 m". }
    else if extendedK { set hoverGateK to "RECOVERY". }
    else { set hoverGateK to "READY". }
  }
  local cruisingK is panStageK="ARM_ACCEL" or panStageK="ACCEL".
  local speedPickK is 0.
  if speed100K:takepress { set speedPickK to 100. }
  if speed150K:takepress { set speedPickK to 150. }
  if speed200K:takepress { set speedPickK to 200. }
  if speed250K:takepress { set speedPickK to 250. }
  if speedPickK>0 and not recAirK and cleanBackK="" and not restoreLiftK and not returningK and (not cRunK or unfoldK="") {
    set cleanGoalK to speedPickK. set actionK to "CR_SELECT_"+speedPickK.
  }
  local cClickK is cBtnK:takepress.
  local airCandidateK is not activeK and not groundK and not mainModeK and panStageK="OFF".
  local airPressK is cClickK and airCandidateK.
  local airDenyK is "".
  if airCandidateK {
    if flightStatusK<>"FLYING" or prepK<>"IDLE" or hK<100 { set airDenyK to "Vuelo / radar >=100 m". }
    else if warpIndexK>0 or blockedK or nowK<warpUntilK or not validAccK or not diagLoadedK { set airDenyK to "Revisar datos / warp". }
    else if not pairK or not auxOkK or auxFaultK or not vtolOffK or
       abs(fanReadK)>=0.005 or abs(jetReadK)>=0.005 or doorStateK<>"CLOSED" or edgarStateK<>"FWD" {
      set airDenyK to "Revisar VTOL / AUX".
    } else if otherLitK or panStateK<>"ON" or panAMK<>"Dry" or panBMK<>"Dry" or
       abs(thrustPanAK-thrustPanBK)>0.8 or pilotK<0.06 { set airDenyK to "Dos Panther DRY con gas". }
    else if hsK<100 or hsK>250 { set airDenyK to "Entre 100 y 250 m/s". }
    else if abs(vsK)>15 { set airDenyK to "VS max +/-15 m/s". }
    else if abs(bankK)>15 { set airDenyK to "Alabeo max 15 deg". }
    else if abs(fpK)>12 { set airDenyK to "Cabeceo max 12 deg". }
    else if hK<80+3*max(0,-vsK)+max(0,-vsK)^2/4 { set airDenyK to "Falta altura para frenar". }
    else if abs(vdot(velK,heading(hdgK+90,0):forevector))>12 { set airDenyK to "Alinear rumbo". }
    else if brakes { set airDenyK to "Quitar frenos". }
    else if emergencyK or fuelLfK<=triggerLfK+planFlowK*(110+max(0,hsK-100)/0.85+max(max(budgetStopK,stopSecsK),hsK/0.56)) {
      set airDenyK to "Reserva insuficiente".
    }
  }
  if airPressK { set cClickK to false. }
  local cStartK is cClickK and not sweepK and not cruisingK and not returningK.
  local zeroPressK is cStartK.
  local fastZK is zeroRunK and accelTargetK>80.
  local zFineK is false.
  local zAssistK is 0.
  local zDeltaK is 0.
  local incPressK is cStartK.
  local selectingK is setCruiseK:takepress.
  if cRunK { set selectingK to false. }
  if not cruisingK { set dragBiasK to 0. }
  if selectingK and not sweepK {
    local chosenSpeedK is cruiseFieldK:text:replace(",","."):tonumber(-1).
    if chosenSpeedK>=10 and chosenSpeedK<=100 {
      if round(chosenSpeedK,1)<>accelTargetK {
        // Keep a small learned drag correction on a step up from A30.
        if not cruisingK or chosenSpeedK<=30 or chosenSpeedK<accelTargetK { set dragBiasK to 0. }
        else { set dragBiasK to min(0.04,dragBiasK). }
      }
      set accelTargetK to round(chosenSpeedK,1).
      set actionK to "SELECT_A"+accelTargetK.
    } else { set alertK to "ACCEL entre 10 y 100 m/s". }
    set cruiseFieldK:text to ""+accelTargetK.
  }
  // Retain speed headroom while slowing down. Ordinary HOVER still has a 12 m/s limit.
  local hardSpeedK is 12.
  if cruisingK or returningK {
    local guardFloorK is 10.
    if cruisingK { set guardFloorK to accelTargetK. }
    if cleanFastK { set guardFloorK to min(252,cleanRefK+3). }
    set speedGuardK to max(guardFloorK,min(speedGuardK,hsK+1)).
    // Retain room for powered deceleration and the automatic return to HOVER.
    if recAirK { set speedGuardK to 252. }
    set hardSpeedK to speedGuardK+5.
  } else { set speedGuardK to accelTargetK. }
  // Only the arrest phase gets extra speed room. Restore normal limits independently.
  if not hoverK or cruisingK or returningK or (not rescueK and (not brakingK or hsK<=10)) { set rescueBrakeK to false. }
  if rescueBrakeK { set hardSpeedK to 25. }
  local attLimitK is 12.
  if levelingK and nowK-captureStartK<6 { set attLimitK to 36. }
  if recAirK { set attLimitK to 22. }
  if hoverK and not groundK and (sas or angleMaxK>attLimitK or hsK>hardSpeedK) {
    if sas { set whyK to "EXTERNAL_SAS". }
    else if hsK>hardSpeedK { set whyK to "LIMIT_H". }
    else if abs(fpK)>attLimitK { set whyK to "LIMIT_PITCH". }
    else { set whyK to "LIMIT_BANK". }
    set alertK to "Salida HOVER: "+whyK.
    set lbK to false.
  }
  // Share paired Dry ignition, throttle ownership and shutdown with pulse tests.
  local accelPressK is accelBtnK:takepress.
  if selectingK and not cruisingK and not returningK { set accelPressK to false. }
  // Accept an explicit resume as soon as both Panthers have spun down.
  if returningK and accelPressK and panStageK="COOL" and panOnK=0 and thrustPanAK+thrustPanBK<0.1 {
    set panStageK to "OFF".
  }
  local resumeK is accelPressK and returningK and panStageK="OFF".
  if accelPressK and panStageK="COOL" { set alertK to "Panther COOL: esperar OFF". }

  // Follow the ground track while rolling level, without chasing an old heading.
  local recTrackK is hdgK.
  if recAirK or airPressK {
    set recTrackK to mod(360+arctan2(vdot(velK,heading(90,0):forevector),vdot(velK,heading(0,0):forevector)),360).
  }
  if recAirK {
    set yawK to recTrackK. set goalYawK to yawK.
    if not autoRecK { set targetK to aslK. }
    // Retain the requested entry speed through the entire recovery.
    if not autoRecK { set cleanRefK to cleanGoalK. }
  }
  local alongK is vdot(velK,heading(yawK,0):forevector).
  local crossSpeedK is vdot(velK,heading(yawK+90,0):forevector).
  // Rates in degrees/s. Leave bank authority for cross-track correction.
  local turnDtK is min(0.65,max(0.01,sampleDtK)).
  local maxTurnK is min(3,57.29578*9.81*tan(7)/max(1,hsK)).
  local turnRadiusK is 0.
  local headingGapK is mod(goalYawK-hdgK+540,360)-180.
  local turningK is false.
  local bankGuardK is 6.
  if cruisingK and (abs(mod(goalYawK-yawK+540,360)-180)>0.1 or abs(turnRateK)>0.01 or nowK<rollOutUntilK) {
    set bankGuardK to 11.
  }
  if recAirK { set bankGuardK to 22. }
  local runLabelK is profileK.
  if panStageK="OFF" { set pulseStartK to nowK. }
  local pulseK is false.
  // Use the ordinary ACCEL interlocks. Never retry a failed start or automatic exit.
  // Measure completed intervals only, never join two short glides across a correction.
  // Only latch after both AUX readbacks and the previous command are zero.
  // Convert normal HOVER/STOP requests into a powered handover while wings carry load.
  // Leave AG2, faults, emergency LAND and hard interlocks in charge.
  local cReturnK is cRunK and (cClickK or hbK or accelPressK or pulseK or incPressK or selectingK).
  local cReserveK is fuelLfK<=triggerLfK+110*planFlowK.
  if cleanFastK and fuelLfK<=triggerLfK+(110+max(0,hsK-100)/0.85)*planFlowK {
    set cReserveK to true.
  }
  if cRunK and foldK="CLEAN" and nowK-cleanAtK>=8 and cleanGoalK>=100 and
     not cleanFastK and not cReturnK and not cReserveK and unfoldK="" and
     abs(vsK)<1.2 and abs(hsK-100)<1.5 and validAccK {
    set cleanFastK to true. set cleanRefK to 100. set cleanWaitK to 0.
    set cleanPrevK to false. set cleanTrimK to trimRefK. set cleanBiasK to 0. set actionK to "CR_RAMP".
  }
  // Keep the existing steering and Panther locks. Freeze the speed ramp, not the pilot's selection.
  if cleanFastK and not recAirK and abs(vsK)>3 and abs(vsK)<=20 and
     cyclingK and foldK="CLEAN" and unfoldK="" and validAccK and axesOkK and
     dryAuxK and vtolOffK and panOnK=2 and hK+6*min(0,vsK)>=90 and
     not exitK and not stopK and not blockedK and not emergencyK and faultK="" and whyK="" {
    set recAirK to true. set autoRecK to true. set recEntryK to nowK.
    set recStableK to 0. set recReturnK to false.
    set recExitK to -100. set cleanPrevK to false. set cleanWaitK to 0.
    set cleanPausedK to false. set excessVsSecsK to 0.
    set cleanRefK to min(250,max(100,hsK)).
    set turnRateK to 0. set rollGuidedK to false.
    set actionK to "CR_AUTO_RECOVER".
  }
  // Capture HOVER once, even above the speed at which the nozzle can be opened.
  if recAirK {
    if cReturnK or cReserveK { set recReturnK to true. }
    if autoRecK and hK+6*min(0,vsK)<90 and cleanBackK="" { set cleanBackK to "CR_MARGIN". }
    set cReturnK to false. set hbK to false. set accelPressK to false.
    // Accept a bounded residual oscillation, never a fast zero crossing.
    local recReadyK is validAccK and axesOkK and abs(bankK)<3 and abs(fpK)<5.4 and
      abs(headingGapK)<2 and abs(pk)<=0.05 and abs(rk)<=0.05 and abs(yk)<=0.05 and
      hsK>=98 and hsK<=252 and abs(hsK-cleanRefK)<=5 and
      (hK>=100 or (autoRecK and hK>=65)) and not satNowK.
    if recReadyK and abs(vsK)<=1.5 and abs(verticalAccK)<=0.65 and abs(dpK)<=0.4 and abs(vsK+2*verticalAccK)<=1.8 {
      set recStableK to recStableK+sampleDtK.
    } else if recReadyK and abs(vsK)<1.8 and abs(dpK)<0.5 and abs(verticalAccK)<0.8 {
      set recStableK to max(0,recStableK-sampleDtK).
    } else { set recStableK to 0. }
    if recStableK>=2.5 and abs(vsK)<=1.25 and abs(vsK+2*verticalAccK)<=1.5 and
       (not autoRecK or (abs(vsK)<=0.75 and abs(vsK+2*verticalAccK)<=1 and abs(dpK)<0.25)) {
      if autoRecK {
        set recExitK to nowK. set climbTrimK to 0.
        if recReturnK { set cleanBackK to "CR_HOVER". }
        if cReserveK { set cleanBackK to "CR_RESERVE". }
      }
      // Manual capture establishes a new ASL target. Automatic recovery retains target and trim.
      if not autoRecK {
        set targetK to aslK. set fieldAK:text to ""+round(aslK,1).
        set cleanBiasK to limK(incCmdK-((cleanTrimK+0.35)*(100/hsK)^2-0.35),0.18).
      }
      set autoRecK to false. set recAirK to false.
      set fieldDK:text to ""+round(yawK,1).
      set speedGuardK to max(cleanRefK+3,hsK+1).
      set actionK to "RECOVER_LOCK". set cReturnK to recReturnK.
      set recReturnK to false.
    }
  }
  if not cleanFastK or abs(vsK)<=3 { set excessVsSecsK to 0. }
  set cleanCreepK to false.
  if not cleanFastK { set climbTrimK to 0. set cleanPausedK to false. }
  if cleanFastK and not recAirK {
    local offsetAltK is aslK-targetK.
    // Height error is a pitch demand. Radar clearance and vertical speed guard the aircraft.
    local clearanceK is hK+6*min(0,vsK).
    if abs(offsetAltK)>15 {
      if not cleanPausedK and cleanBackK="" and actionK<>"RECOVER_LOCK" { set actionK to "CR_ALT_CORRECT". }
      set cleanPausedK to true.
    } else if abs(offsetAltK)<10 {
      if cleanPausedK and cleanBackK="" { set actionK to "CR_ALT_OK". }
      set cleanPausedK to false.
    }
    // Feed the Panther drag correction only. Pitch has its own trim integrator.
    if validAccK and cleanBackK="" and offsetAltK< -5 and vsK<0.6 {
      set climbTrimK to min(0.18,climbTrimK+0.0012*min(10,-offsetAltK-5)*sampleDtK).
    } else if offsetAltK> -3 or vsK>0.8 or cleanBackK<>"" {
      set climbTrimK to max(0,climbTrimK-0.018*gasDtK).
    }
    if cleanBackK="CR_MARGIN" {
      if cReserveK { set cleanBackK to "CR_RESERVE". }
      else if cReturnK { set cleanBackK to "CR_HOVER". }
      else if speedPickK>0 and unfoldK="" {
        if validAccK and clearanceK>=110 and abs(vsK)<=1.5 and abs(bankK)<3 {
          set cleanBackK to "". set cleanGoalK to speedPickK.
          set cleanRefK to min(250,max(100,hsK)).
          set cleanWaitK to 0. set cleanPrevK to false.
          set actionK to "CR_RESELECT_"+speedPickK.
        } else { set alertK to "Esperar radar 110 m / VS +/-1.5". }
      }
    }
    if abs(vsK)>3 and validAccK {
      set excessVsSecsK to excessVsSecsK+sampleDtK.
    }
    if cleanBackK="" {
      if cReturnK { set cleanBackK to "CR_HOVER". }
      else if cReserveK { set cleanBackK to "CR_RESERVE". }
      else if clearanceK<90 or abs(vsK)>3 { set cleanBackK to "CR_MARGIN". }
      if cleanBackK<>"" { set actionK to "CR_DECEL". }
    }
    set hbK to false. set accelPressK to false. set cReturnK to false.
    local cleanAimK is cleanGoalK.
    if cleanBackK<>"" { set cleanAimK to 100. }
    // Panther speed request in m/s per second. Keep the existing tracking gap.
    local slewSpeedK is min(1.35,0.50+0.009*max(0,hsK-100)).
    if cleanAimK>cleanRefK {
      set slewSpeedK to min(1.6,0.85+0.010*max(0,hsK-100)).
      if abs(offsetAltK)>8 or abs(vsK)>0.75 {
        set slewSpeedK to 0.55. set cleanCreepK to true.
      }
      if cleanPausedK { set slewSpeedK to 0.35. }
    } else if abs(vsK)>1.5 or abs(offsetAltK)>8 {
      set slewSpeedK to 0.4.
    }
    // Give the pitch loop time to settle before resuming the selected acceleration.
    if cleanBackK="" and cleanAimK>cleanRefK and nowK-recExitK<10 {
      set slewSpeedK to min(slewSpeedK,0.12*max(0,nowK-recExitK-4)).
    }
    if validAccK {
      local refStepK is limK(cleanAimK-cleanRefK,slewSpeedK*sampleDtK).
      if (refStepK>0 and cleanRefK-hsK<3) or (refStepK<0 and cleanRefK-hsK> -3) {
        set cleanRefK to min(250,max(100,cleanRefK+refStepK)).
      }
    }
    if cleanBackK<>"" and cleanAimK=100 and cleanRefK<=100.01 and abs(hsK-100)<=1 and abs(vsK)<0.4 and
       abs(aslK-targetK)<3 and abs(fpK-zTrimK)<0.6 and validAccK {
      if cleanPrevK { set cleanWaitK to cleanWaitK+sampleDtK. }
      set cleanPrevK to true.
    } else { set cleanWaitK to 0. set cleanPrevK to false. }
    if cleanWaitK>=4 {
      set cleanFastK to false. set cleanRefK to 100.
      set trimRefK to cleanTrimK+limK(cleanBiasK,0.15).
      set speedGuardK to 100.
      if cleanBackK<>"" { set unfoldK to cleanBackK. set cReturnK to true. }
    }
  }
  // Measure full cycles between upward VS crossings, with hysteresis for noise.
  if cleanFastK and not recAirK and cleanBackK="" and validAccK and abs(hsK-cleanGoalK)<3 {
    if oscStartK>=0 and nowK-oscStartK>55 {
      set oscStartK to -1. set oscPeriodK to 0. set oscSpanK to 0. set oscVsK to 0.
    }
    if vsK< -0.12 { set oscRiseK to true. }
    if oscRiseK and vsK>=0.02 {
      if oscStartK>=0 and nowK-oscStartK>=10 {
        set oscPeriodK to nowK-oscStartK. set oscSpanK to oscHighK-oscLowK.
        set oscVsK to oscPeakK.
      }
      if oscStartK<0 or nowK-oscStartK>=10 {
        set oscStartK to nowK. set oscLowK to aslK. set oscHighK to aslK. set oscPeakK to 0.
      }
      set oscRiseK to false.
    }
    set oscLowK to min(oscLowK,aslK). set oscHighK to max(oscHighK,aslK).
    set oscPeakK to max(oscPeakK,abs(vsK)).
  } else {
    set oscStartK to -1. set oscRiseK to false. set oscPeriodK to 0. set oscSpanK to 0. set oscVsK to 0.
  }
  // Temporary margin for the drag and lift change. Never delay pilot or fuel requests.
  local settlingDoorsK is cyclingK and (foldK="CLOSING" or (foldK="CLEAN" and nowK-cleanAtK<8)).
  local openingDoorsK is cyclingK and (foldK="OPENING" or foldK="IGNITING").
  local relightBlendK is cRunK and restoreLiftK and nowK-relitAtK<5.
  local doorMarginK is settlingDoorsK or openingDoorsK or relightBlendK.
  if (openingDoorsK or relightBlendK) and abs(vsK)>2 and validAccK {
    set doorVsTimeK to doorVsTimeK+sampleDtK.
  } else { set doorVsTimeK to 0. }
  local marginVsK is 0.65.
  local marginAltK is 4.
  local marginSpeedK is 1.5.
  if settlingDoorsK { set marginVsK to 1.2. set marginAltK to 5. set marginSpeedK to 1.9. }
  if cyclingK and not cleanFastK and (hK<85 or abs(aslK-targetK)>marginAltK or abs(vsK)>marginVsK or abs(hsK-100)>marginSpeedK) and unfoldK="" {
    set unfoldK to "CR_MARGIN".
  }
  if cyclingK and unfoldK<>"" { set cReturnK to true. }
  if cRunK and not cleanFastK and (cReturnK or cReserveK) {
    set hbK to false. set pulseK to false. set accelPressK to false.
    set incPressK to false. set selectingK to false.
    if not restoreLiftK {
      set cReasonK to "CR_HOVER".
      if cReserveK { set cReasonK to "CR_RESERVE". }
      if wingRunK and incCmdK>zBaseK {
        set restoreLiftK to true. set legTimeK to nowK.
        set liftReasonK to cReasonK. set actionK to cReasonK.
      } else { set hbK to true. }
    }
  }
  local lockWasK is zeroLockK.
  local stableWingK is zeroRunK and seekK and wingRunK and not restoreLiftK and wingOnlyK and
    validAccK and axesOkK and not blockedK and not turningK and panOnK=2 and hK>=60.
  local lockHeightK is abs(aslK-targetK)<=1.5.
  if cRunK and accelTargetK=100 and abs(aslK-targetK)<=2.5 and (targetK-aslK)*vsK>0 {
    set lockHeightK to true.
  }
  if not zeroLockK and stableWingK and lockHeightK and abs(vsK)<=0.25 and
     abs(hsK-accelTargetK)<=0.5 and abs(alongK-accelTargetK)<=0.5 and abs(crossSpeedK)<=0.5 and abs(bankK)<=2 and
     fpK>=zTrimK-0.23 and fpK<=zTrimK+0.42 and abs(noseErrK)<=0.45 and satTimeK<2 {
    set zeroLockK to true. set lockSinceK to nowK. set goodPrevK to false.
    set actionK to zNameK+"_LOCK".
    if cRunK { set actionK to "CR_LOCK". }
  }
  local zeroGoodK is zeroLockK and stableWingK and
    abs(hsK-accelTargetK)<=0.5 and abs(alongK-accelTargetK)<=0.5 and abs(crossSpeedK)<=0.5 and abs(bankK)<=2 and
    abs(aslK-targetK)<3 and abs(vsK)<=0.35.
  if zeroGoodK and goodPrevK { set streakK to streakK+sampleDtK. }
  else { set streakK to 0. }
  set goodPrevK to zeroGoodK.
  if zeroRunK { set bestZeroK to max(bestZeroK,streakK). }
  // Only debounce small positive excursions on consecutive valid fast-Z cycles.
  set zRiseNowK to fastZK and seekK and not restoreLiftK and validAccK and vsK>=0.55.
  set zBleedK to false.
  // Four-second projection, only while moving away from the held altitude.
  local cHeightK is aslK-targetK.
  local cAwayK is cHeightK*vsK>0.
  local cRiskK is (cAwayK and (abs(cHeightK+4*vsK)>=7 or abs(vsK)>=1.25)) or
    (zeroLockK and not settlingDoorsK and abs(vsK)>=0.9).
  local sweepStopK is "".
  local sweepLaunchK is false.
  if sweepK {
    if not cruisingK { set sweepK to false. }
    else if incPressK or selectingK or newHeadingK or (not recAirK and abs(rk)>0.05) { set sweepStopK to "AUTO_CANCEL". }
    else if hK<60 { set sweepStopK to "AUTO_RADAR". }
    else if not cRunK and (nowK-sweepTimeK>=540 or nowK-legTimeK>=125) { set sweepStopK to "AUTO_TIMEOUT". }
    else if cleanFastK {
      // The only permitted fast configuration is CLEAN with both AUX commands locked.
      if not cyclingK or not zeroLockK or foldK<>"CLEAN" or not axesOkK or not validAccK {
        set sweepStopK to "CR_DATA".
      } else if recAirK and (hsK<94 or hsK>255 or abs(fpK)>18) {
        set sweepStopK to "RECOVER_LIMIT".
      } else if not recAirK and (hsK<94 or hsK>255 or abs(bankK)>4 or abs(crossSpeedK)>1.2) {
        set sweepStopK to "CR_ENVELOPE".
      }
    }
    else if cRunK and not restoreLiftK and not zeroLockK and nowK-legTimeK>=180 {
      if wingRunK and incCmdK>zBaseK {
        set restoreLiftK to true. set legTimeK to nowK.
        set liftReasonK to "CR_ENTRY_TIMEOUT". set actionK to liftReasonK.
      } else { set sweepStopK to "CR_ENTRY_TIMEOUT". }
    }
    else if cRunK and wingRunK and not restoreLiftK and incCmdK>zBaseK and cRiskK {
      set restoreLiftK to true. set legTimeK to nowK.
      set liftReasonK to "CR_DESCENSO".
      if vsK>0 { set liftReasonK to "CR_ASCENSO". }
      set actionK to liftReasonK.
    }
    else if wingRunK and restoreLiftK {
      // Keep speed while transferring lift back to the VTOL pair before normal braking.
      // Preserve the original incidence-only exit. Z runs need sustained actual lift.
      local liftOkK is incCmdK<=zBaseK+0.001 and fanK>=1 and jetK>=1 and twK>=0.12 and abs(vsK)<0.4.
      local restoreAgeK is nowK-legTimeK.
      if zeroRunK {
        local cmdGapK is abs(incCmdK-zBaseK).
        local actualGapK is abs(fpK-zBaseK).
        local enginesReadyK is liveAuxK and fanK>=1 and jetK>=1 and twK>=0.12.
        set liftOkK to enginesReadyK and validAccK and cmdGapK<=0.4 and actualGapK<0.35 and
          abs(verticalAccK)<0.25 and abs(vsK)<=0.50.
        if liftOkK {
          if levelPrevK { set levelTimeK to levelTimeK+sampleDtK. }
          set levelPrevK to true.
        } else { set levelTimeK to 0. set levelPrevK to false. }
        // Grant 20 s from each measurable improvement, capped at 75 s total.
        if validAccK and enginesReadyK and abs(vsK)<=0.5 and
           (actualGapK<bestRestoreGapK-0.05 or twK>bestRestoreTwK+0.015 or levelTimeK>0) {
          set bestRestoreGapK to min(bestRestoreGapK,actualGapK).
          set bestRestoreTwK to max(bestRestoreTwK,twK).
          set restoreLimitK to min(75,max(restoreLimitK,restoreAgeK+20)).
        }
      }
      if liftOkK and (not zeroRunK or levelTimeK>=3) {
        set sweepStopK to liftReasonK.
      } else if restoreAgeK>=restoreLimitK or (not zeroRunK and restoreAgeK>30) {
        set sweepStopK to "INC_RESTORE_TIMEOUT".
      }
    }
    else if zeroRunK and not axesOkK { set sweepStopK to "PITCH_DATA". }
    else if zeroRunK and wingRunK and incCmdK>zBaseK and satTimeK>=2 and abs(noseErrK)>0.6 {
      set restoreLiftK to true. set legTimeK to nowK.
      set liftReasonK to zNameK+"_PITCH". set actionK to liftReasonK.
    }
    else if zeroRunK and seekK {
      local endZeroK is "".
      if zeroLockK and not cyclingK and (not liveAuxK or not wingOnlyK) { set endZeroK to zNameK+"_AUX". }
      else if zeroLockK and (not validAccK or blockedK) { set endZeroK to zNameK+"_SAMPLE". }
      else if zeroLockK and (hsK<accelTargetK-2 or hsK>accelTargetK+2 or abs(bankK)>4 or abs(crossSpeedK)>1) { set endZeroK to zNameK+"_SPEED". }
      else if not cRunK and (aslK-targetK>=3 or vsK>=0.65 or (vsK>=0.55 and (not fastZK or not validAccK or zRisePrevK))) { set endZeroK to zNameK+"_CLIMB". }
      else if (not cRunK and (vsK<= -0.55 or aslK-targetK<= -3)) or hsK<accelTargetK-2 { set endZeroK to zNameK+"_LIFT". }
      else if not cRunK and zeroLockK and streakK>=30 { set endZeroK to zNameK+"_DONE". set zDoneK to true. }
      else if not (cRunK and zeroLockK) and nowK-legTimeK>=100 { set endZeroK to zNameK+"_TIMEOUT". }

      if endZeroK<>"" {
        set restoreLiftK to true. set legTimeK to nowK.
        set liftReasonK to endZeroK. set actionK to endZeroK.
      }
    }
    else if cRunK and wingRunK and cmdK<=0.05 and liveAuxK and validAccK and abs(hsK-100)<=0.8 {
      // Estimate trim from the ramp before the plateau. Keep the final AUX handoff continuous.
      set zTrimK to max(incCmdK,min(4.5,incCmdK+cmdK/zSlopeK)).
      set trimRefK to zTrimK. set seekK to true. set legTimeK to nowK.
      set actionK to "CR_FINE".
    }
    else if not cRunK and wingRunK and cmdK<0.00005 and (vsK>0.35 or aslK-targetK>2.5) {
      set restoreLiftK to true. set legTimeK to nowK.
      set liftReasonK to "INC_ZERO_CLIMB". set actionK to "INC_ZERO_CLIMB".
    }
    else if cRunK and wingRunK {
      // Continuous approach; trim from measured AUX, using ~10 percentage points/deg at 100.
      local cReadyK is validAccK and liveAuxK and abs(incCmdK-incStepK)<0.01 and
        abs(fpK-incCmdK)<0.24 and abs(vsK)<0.22 and abs(verticalAccK)<0.16 and
        abs(aslK-targetK)<1.5 and abs(alongK-100)<0.5 and abs(bankK)<2 and abs(crossSpeedK)<0.5.
      if cReadyK and cPrevK { set cStableK to cStableK+sampleDtK. }
      else { set cStableK to 0. }
      set cPrevK to cReadyK.
      if cStableK>=5 {
        if cmdK<=0.026 {
          set zTrimK to min(4.5,incStepK+cmdK/zSlopeK).
          set trimRefK to zTrimK. set seekK to true. set legTimeK to nowK.
          set actionK to "CR_SEEK".
        } else if incStepK<4.2 {
          set incStepK to min(4.2,incStepK+min(0.35,(cmdK-0.018)/zSlopeK)).
          set cStableK to 0. set cPrevK to false.
        } else {
          set restoreLiftK to true. set legTimeK to nowK.
          set liftReasonK to "CR_TRIM_LIMIT". set actionK to liftReasonK.
        }
      }
    }
    else if not wingRunK and incRunK and incReadyK and cmdK<=0.085 and vsK>0.25 { set sweepStopK to "INC_MIN_VTOL". }
    else if incRunK and incReadyK and winPassK and sampleSpeedK=accelTargetK and validAccK and
            abs(vsK)<=0.4 and abs(fpK-incStepK)<=0.35 and abs(alongK-accelTargetK)<=0.5 and
            abs(aslK-targetK)<=1.5 and abs(bankK)<=2 and abs(crossSpeedK)<=0.5 {
      // Calibrate gas per degree from this flight, bounded around the speed model.
      if fastZK and abs(incStepK-zBaseK)<0.01 { set zStartGasK to cmdK. }
      // Latch the finer increment until the end of this run, even if AUX rebounds.
      if fastZK and cmdK<=0.08 { set fineStepK to true. }
      if zeroRunK and (incStepK>=5 or (fastZK and cmdK<=0.023)) {
        // Estimate zero thrust trim from measured AUX at the last stable plateau.
        if fastZK {
          if zStartGasK>cmdK and incStepK-zBaseK>=0.9 {
            local measuredSlopeK is (zStartGasK-cmdK)/(incStepK-zBaseK).
            set zSlopeK to max(0.75*zSlopeK,min(1.15*zSlopeK,measuredSlopeK)).
          }
          set zTrimK to min(5.35,incStepK+cmdK/zSlopeK).
        }
        set seekK to true. set trimRefK to zTrimK. set legTimeK to nowK. set actionK to zNameK+"_SEEK".
        set sampleRunK to 0. set aeroSumK to 0.
      } else if wingRunK and incStepK>=6 {
        set restoreLiftK to true. set legTimeK to nowK.
        set liftReasonK to "INC_DONE". set actionK to "INC_RESTORE".
      } else if not wingRunK and incStepK>=5 { set sweepStopK to "INC_DONE". }
      else {
        if fastZK and fineStepK { set incStepK to min(5,round(incStepK+0.2,1)). }
        else if wingRunK { set incStepK to incStepK+0.5. }
        else { set incStepK to incStepK+1. } set legTimeK to nowK.
        set sampleRunK to 0. set aeroSumK to 0.
        set actionK to "INC_I"+incStepK.
      }
    }
    else if not incRunK and sampleRunK>=15 and sampleSpeedK=accelTargetK {
      if accelTargetK>=100 { set sweepStopK to "AUTO_DONE". }
      else {
        set accelTargetK to accelTargetK+10.
        set cruiseFieldK:text to ""+accelTargetK.
        set legTimeK to nowK. set actionK to "AUTO_A"+accelTargetK.
      }
    }
  } else if cStartK and (cReserveK or not axesOkK or not liveAuxK) {
    set alertK to "CRUISE: revisar PITCH / AUX".
    if cReserveK { set alertK to "CRUISE: reserva LF". }
  } else if zeroPressK and not axesOkK {
    set alertK to zNameK+": falta PITCH / HOVER".
  } else if incPressK {
    if panStageK<>"OFF" or returningK or not hoverK or not activeK or brakingK or settlingK or hK<80 or hK>250 or abs(headingGapK)>2 {
      set alertK to "AUTO: HOVER HOLD 80-250 m".
    } else if not selectingK and not pulseK and not accelPressK and not exitK {
      set sweepLaunchK to true. set accelPressK to true.
      set accelTargetK to 50.
      if incPressK { set accelTargetK to 80. }
      if cStartK { set zPickK to 100. set zNameK to "Z100". }
      if zeroPressK { set accelTargetK to zPickK. }
      set speedGuardK to accelTargetK.
      set cruiseFieldK:text to ""+accelTargetK.
    }
  }
  set zRisePrevK to zRiseNowK.
  local jetCeilK is 0.10+0.004*max(0,accelTargetK-60).
  // Normal A80 approach first. Allow extra authority only during the incidence ramp/hold.
  if incRunK or (incPressK and sweepLaunchK) { set jetCeilK to 0.24. }
  if incRunK and incReadyK { set jetCeilK to 0.40. }
  if fastZK or (zeroPressK and sweepLaunchK and zPickK>80) {
    set jetCeilK to 0.24*(accelTargetK/80)^2.
    if incReadyK { set jetCeilK to 0.40*(accelTargetK/80)^2. }
  }
  if cleanFastK { set jetCeilK to 1. }
  local leadDeltaK is 0.
  local pulsePctK is 5.
  local pulseSecondsK is 6.
  local pairCapK is 11.
  if profileK="P1" {
    set pulsePctK to 3. set pulseSecondsK to 4. set pairCapK to 8.
  } else if profileK="P3" {
    set pulsePctK to 10. set pulseSecondsK to 8. set pairCapK to 21.
  }
  if cruisingK or (returningK and panStageK="COOL") or (accelPressK and panStageK="OFF") {
    set runLabelK to "A"+accelTargetK. set pulsePctK to 100*jetCeilK. set pulseSecondsK to 0. set pairCapK to 210*max(jetCeilK,0.10+0.004*max(0,speedGuardK-60)).
  }
  // CRUISE holds one fixed speed. Keep proportional speed control through small overshoots.
  local holdPanK is cRunK and (zeroLockK or restoreLiftK).
  local panFloorK is 0.
  local slowingK is cruisingK and not holdPanK and alongK>accelTargetK+1.
  local cVsMaxK is 1.
  local cAltMaxK is 5.
  if cRunK {
    set cAltMaxK to 10.
    if not zeroLockK or restoreLiftK or cyclingK { set cVsMaxK to 1.5. }
    if doorMarginK { set cVsMaxK to 2.0. }
    if doorVsTimeK>0 and doorVsTimeK<4 and hK>=90 and abs(aslK-targetK)<8 and axesOkK {
      set cVsMaxK to 3.5.
    }
    if cleanFastK {
      set cVsMaxK to 3. set cAltMaxK to 20.
      // Brief recovery window only during verified CLEAN deceleration.
      if cleanBackK<>"" and excessVsSecsK>0 and excessVsSecsK<2.5 and
         validAccK and axesOkK and cyclingK and foldK="CLEAN" and hK>=100 {
        set cVsMaxK to 4.5.
      }
    }
  }
  if recAirK { set cVsMaxK to 20. }
  local vetoK is "".
  if exitK or stopK or faultK<>"" or whyK<>"" or badK { set vetoK to "SALIDA". }
  else if not activeK or not hoverK or groundK or spoolK or riseK or landK or rateK<>0 { set vetoK to "HOVER ALT". }
  else if lbK or abK or vbK or hbK or captureK or sasPressK or (newHeadingK and not cruisingK) or tbK or testPressK { set vetoK to "MANDO". }
  else if settlingK { set vetoK to "FRENO VS". }
  else if (not alignedK and not cyclingK) or not auxOwnedK or not auxOkK or auxFaultK or mainModeK { set vetoK to "AUX". }
  else if emergencyK or lowFuelK { set vetoK to "RESERVA". }
  else if hK<25 { set vetoK to "MIN 25m". }
  else if blockedK or nowK<warpUntilK { set vetoK to "WARP". }
  else if pilotK>0.001 { set vetoK to "GAS 0". }
  else if panCountK<>2 or panAMK<>"Dry" or panBMK<>"Dry" or min(panALK,panBLK)<=0 or abs(panALK-panBLK)>1 { set vetoK to "PAR DRY". }
  else if (not recAirK or nowK-resumeAtK>=4) and (abs(pk)>0.05 or abs(yk)>0.05 or (recAirK and abs(rk)>0.05) or (not cruisingK and (abs(rk)>0.05 or abs(mod(goalYawK-yawK+540,360)-180)>1))) { set vetoK to "MANDO". }
  else if (not recAirK and (abs(fpK)>6.6 or (abs(fpK)>6 and (not wingRunK or fpK<0 or incStepK<6)))) or abs(bankK)>bankGuardK { set vetoK to "ACTITUD". }
  else if abs(vsK)>cVsMaxK { set vetoK to "VS". }
  else if (not cleanFastK and abs(aslK-targetK)>cAltMaxK) or (not cruisingK and abs(aslK-targetK)>2) { set vetoK to "ALTURA". }
  else if resumeK and (hsK>103 or alongK < -0.25 or abs(crossSpeedK)>1.5 or abs(headingGapK)>5) { set vetoK to "ALINEAR". }
  else if not cruisingK and not resumeK and hsK>2 { set vetoK to "VELOCIDAD". }
  else if cruisingK and hsK>speedGuardK+3 { set vetoK to "VELOCIDAD". }
  else if cruisingK and abs(crossSpeedK)>1.5 { set vetoK to "LATERAL". }
  else if thrustPanAK+thrustPanBK>pairCapK or abs(thrustPanAK-thrustPanBK)>0.8 { set vetoK to "EMPUJE". }

  if panStageK="OFF" {
    if pulseK or accelPressK {
      if pulseK and accelPressK { set panResultK to "MANDO". }
      else if vetoK<>"" { set panResultK to vetoK. }
      else if panOnK<>0 or thrustPanAK+thrustPanBK>0.1 { set panResultK to "NO OFF". }
      else if not resumeK and (brakingK or hsK>0.25 or abs(vsK)>0.4 or abs(aslK-targetK)>1) { set panResultK to "ESPERA". }
      else {
        set panResultK to "-". set panPeakK to 0.
        set panGasK to 0. lock throttle to panGasK.
        set pulseStartK to nowK. set panStageK to "ARM".
        if accelPressK { set panStageK to "ARM_ACCEL". set actionK to "ACCEL_ARM". }
        if resumeK {
          set speedGuardK to max(accelTargetK,hsK).
          set actionK to "ACCEL_RESUME".
          set rejoinK to true. set rejoinAtK to nowK.
          set rejoinRefK to lastNoseRefK.
        }
        motorAK:activate(). motorBK:activate().
      }
    }
  } else if panStageK="COOL" {
    if panOnK=0 and thrustPanAK+thrustPanBK<0.2 { if panResultK="PEND" { set panResultK to "OK". } set panStageK to "OFF". }
    else if nowK-pulseStartK>2 or exitK or not activeK {
      set panStageK to "OFF".
      if panOnK>0 or panResultK="PEND" { set panResultK to "CHECK OFF". }
    } else if panOnK>0 and panCountK=2 {
      motorAK:shutdown(). motorBK:shutdown().
    }
  } else {
    local ageK is nowK-pulseStartK.
    if sweepStopK<>"" and vetoK="" { set vetoK to sweepStopK. }
    if pulseK or (accelPressK and cruisingK) { set vetoK to "STOP". }
    if cruisingK and hbK { set vetoK to "HOVER". set hbK to false. }
    // Never feed vertical throttle into a horizontal nozzle. Latch requests even during closing.
    if cyclingK and restoreLiftK {
      if unfoldK="" { set unfoldK to liftReasonK. }
      set restoreLiftK to false.
    }
    if cyclingK and (not dryAuxK or panOnK<>2) { set vetoK to "CR_AUX_PAN". }
    if vetoK="" and cRunK and zeroLockK and not restoreLiftK {
      local foldAgeK is nowK-foldAtK.
      if foldK="READY" {
        if nowK-lockSinceK>=8 and wingOnlyK and dryAuxK and validAccK and alignedK and
           panOnK=2 and hK>=90 and abs(vsK)<=0.30 and abs(aslK-targetK)<3 and abs(hsK-100)<0.5 and
           fanMotorK:thrust+jetMotorK:thrust<0.05 and not cReserveK {
          fanMotorK:shutdown(). jetMotorK:shutdown().
          set openDragK to panGasK.
          set foldK to "STOPPING". set foldAtK to nowK. set actionK to "CR_VTOL_OFF".
        }
      } else if foldK="STOPPING" {
        if vtolOffK and foldAgeK>=0.6 {
          if unfoldK<>"" {
            set foldK to "OPENING". set foldAtK to nowK.
          } else if alignedK and doorModK:hasevent("Close") and nozzleK:hasfield("Deploy") {
            doorModK:doevent("Close"). nozzleK:setfield("Deploy",false).
            set foldK to "CLOSING". set foldAtK to nowK. set actionK to "CR_CLOSE".
          } else { set unfoldK to "CR_CONFIG". }
        } else if foldAgeK>6 { set vetoK to "CR_STOP_FAIL". }
      } else if foldK="CLOSING" {
        if not vtolOffK { set vetoK to "CR_IGN_UNEXPECTED". }
        else if foldAgeK>=3.5 and doorStateK="CLOSED" and edgarStateK="FWD" {
          set foldK to "CLEAN". set cleanAtK to nowK. set actionK to "CR_CLEAN".
        } else if foldAgeK>=8 {
          if unfoldK="" { set unfoldK to "CR_CLOSE_FAIL". }
          if doorStateK="CLOSED" { doorModK:doevent("Open"). }
          if edgarStateK="FWD" { nozzleK:setfield("Deploy",true). }
          set foldK to "OPENING". set foldAtK to nowK. set actionK to "CR_OPEN_RETRY".
        }
      } else if foldK="CLEAN" {
        set cleanSecsK to nowK-cleanAtK.
        if not vtolOffK { set vetoK to "CR_IGN_UNEXPECTED". }
        else if cleanFastK and (doorStateK<>"CLOSED" or edgarStateK<>"FWD") {
          set vetoK to "CR_CONFIG".
        } else if not cleanFastK and (unfoldK<>"" or doorStateK<>"CLOSED" or edgarStateK<>"FWD") {
          if hsK>103 {
            set vetoK to "CR_OPEN_SPEED".
          } else {
          if unfoldK="" { set unfoldK to "CR_CONFIG". }
          if doorStateK="CLOSED" { doorModK:doevent("Open"). }
          if edgarStateK="FWD" { nozzleK:setfield("Deploy",true). }
          set foldK to "OPENING". set foldAtK to nowK. set actionK to "CR_OPEN".
          }
        }
      } else if foldK="OPENING" {
        if not vtolOffK { set vetoK to "CR_IGN_UNEXPECTED". }
        else if foldAgeK>10 { set vetoK to "CR_OPEN_FAIL". }
        else if alignedK and foldAgeK>=3.5 {
          fanMotorK:activate(). jetMotorK:activate().
          set foldK to "IGNITING". set foldAtK to nowK. set actionK to "CR_RELIGHT".

        }
      } else if foldK="IGNITING" {
        if not alignedK or foldAgeK>6 { set vetoK to "CR_IGN_FAIL". }
        // First confirmed zero-thrust ignition sample after the mechanical delay.
        else if liveAuxK and wingOnlyK and validAccK and foldAgeK>=0.6 {
          set relitAtK to nowK.
          set foldK to "READY". set restoreLiftK to true. set legTimeK to nowK.
          set liftReasonK to unfoldK. set actionK to "CR_VTOL_READY".
          set idleUntilK to nowK+4.
        }
      }
    }
    if vetoK="" {
      if panStageK="ARM" or panStageK="ARM_ACCEL" {
        if panOnK=2 {
          set pulseStartK to nowK. set panStageK to "PULSE".
          if cruisingK {
            set panStageK to "ACCEL". set actionK to "ACCEL_ON".
            set returningK to false. set brakingK to false.
          }
        } else if ageK>=2 { set vetoK to "IGN". }
      } else {
        set panPeakK to max(panPeakK,min(thrustPanAK,thrustPanBK)).
        if panOnK<>2 { set vetoK to "IGN". }
        else if cruisingK {
          // Predict remaining jet spool-down. Reduce gas early near target.
          local panRefK is accelTargetK.
          if cleanFastK { set panRefK to cleanRefK. }
          local coastK is max(0,netAccK).
          if cleanFastK { set coastK to limK(netAccK,2). }
          // Learn the remaining steady throttle. Do not integrate while braking.
          local biasWindowK is 4.
          if panRefK>30 { set biasWindowK to 8. }
          local biasCeilK is 0.08.
          if panRefK>30 { set biasCeilK to max(0.15,jetCeilK). }
          if not slowingK and not brakeOwnedK and panRefK>10 and abs(panRefK-alongK)<biasWindowK and (panRefK<=30 or panGasK<jetCeilK-0.0001 or alongK>panRefK) {
            local biasGainK is 0.008.
            if panRefK-alongK>1.5 { set biasGainK to 0.002. }
            set dragBiasK to max(0,min(biasCeilK,dragBiasK+biasGainK*gasDtK*(panRefK-alongK))).
          }
          // Account for jet spool-down earlier during approach above A10.
          local leadSecsK is 1.25.
          if panRefK>10 and alongK<panRefK { set leadSecsK to 1.25+0.4*min(1,max(0,panRefK-alongK-1)). }
          set leadDeltaK to leadSecsK*coastK.
          local requestGasK is max(0,min(jetCeilK,0.008+dragBiasK+0.032*(panRefK-alongK-leadDeltaK))).
          // Keep the engines lit and the new target active during a speed reduction.
          if slowingK { set requestGasK to 0. }
          if not cleanFastK and holdPanK and openDragK>0 and not brakeOwnedK {
            // Recover the measured open-door power as drag returns, then blend it out.
            local supportK is 0.60.
            if foldK="OPENING" or foldK="IGNITING" { set supportK to 0.95. }
            if restoreLiftK { set supportK to 0.95-0.35*min(1,max(0,(nowK-relitAtK)/5)). }
            local taperK is max(0,min(1,(3-(alongK-panRefK))/1.5)).
            set panFloorK to min(jetCeilK,openDragK*supportK*taperK).
            set requestGasK to max(requestGasK,panFloorK).
          }
          // Feed forward only a small climb drag correction. Fade out at the speed target.
          if cleanFastK and not recAirK and cleanBackK="" and not slowingK and climbTrimK>0 {
            local climbGasK is 0.08*climbTrimK*min(1,max(0,panRefK-alongK-leadDeltaK)).
            set requestGasK to min(jetCeilK,requestGasK+climbGasK).
          }
          if brakeOwnedK { set requestGasK to 0. }
          local jetRampK is 0.04.
          if holdPanK and (foldK="OPENING" or foldK="IGNITING" or nowK-relitAtK<5) {
            set jetRampK to 0.08.
          }
          if rejoinK and (abs(vsK)>0.55 or nowK-rejoinAtK<2) { set jetRampK to 0.022. }
          if cleanFastK {
            set requestGasK to max(0.06,max(panGasK-0.06*gasDtK,requestGasK)).
          }
          if cleanFastK and nowK-resumeAtK<5 {
            set requestGasK to panGasK+limK(requestGasK-panGasK,0.02*gasDtK).
          }
          set panGasK to min(requestGasK,panGasK+jetRampK*gasDtK).
          if ageK>5 and alongK<5 and min(thrustPanAK,thrustPanBK)<0.1 { set vetoK to "SIN EMP". }
        }
        else if ageK>=pulseSecondsK {
          set vetoK to "PEND".
          if panPeakK<0.1 or min(thrustPanAK,thrustPanBK)<0.1 { set vetoK to "SIN EMP". }
        } else { set panGasK to (pulsePctK/100)*min(1,ageK). }
      }
    }
    if vetoK<>"" and foldK<>"READY" and not groundK and not stopK {
      // No automatic braking with unavailable lift. Preserve forward propulsion for the pilot.
      set airManualK to true. set foldFaultK to vetoK.
      set panResultK to vetoK. set panStageK to "OFF".
      set exitK to true. set cmdK to 0. set returningK to false.
      unlock throttle.
      if pairK {
        if fanOnK { fanMotorK:shutdown(). }
        if jetOnK { jetMotorK:shutdown(). }
      }
      set ship:control:pilotmainthrottle to panGasK.
      set foldK to "READY".
    } else if vetoK<>"" {
      set panGasK to 0. set ship:control:pilotmainthrottle to 0.
      if panCountK>=1 { motorAK:shutdown(). }
      if panCountK>=2 { motorBK:shutdown(). }
      unlock throttle.
      if cruisingK and activeK and hoverK and not exitK and not stopK and faultK="" and whyK="" {
        // Cancel any unfinished turn on exit. Subsequent HDG commands still work in HOVER.
        set goalYawK to yawK.
        set fieldDK:text to ""+round(yawK,1).
        // Brake against actual velocity, never return to the departure anchor.
        set hRefK to v(0,0,0). set brakingK to true. set returningK to true.
        set actionK to "ACCEL_END_"+vetoK.
        set alertK to "FRENO / "+vetoK.
      }
      if zeroRunK and vetoK<>(zNameK+"_DONE") { set zDoneK to false. }
      set panResultK to vetoK. set pulseStartK to nowK.
      set panStageK to "COOL".
      if exitK or stopK or faultK<>"" { set panStageK to "OFF". }
    }
  }
  if sweepLaunchK {
    if panStageK="ARM_ACCEL" {
      set sweepK to true. set legTimeK to nowK. set sweepTimeK to nowK.
      set actionK to "AUTO_A50".
      if incPressK {
        set firstIncK to 4.
        set zStartGasK to -1. set zRisePrevK to false.
        set fineStepK to false. set zPauseK to false.
        set zDoneK to false. set zBaseK to 4. set zTrimK to 5.38. set zSlopeK to 0.082.
        if zeroPressK and zPickK>80 {
          set zBaseK to 2.5.
          if zPickK=100 { set zBaseK to 1.8. }
          set zSlopeK to 0.082*(zPickK/80)^2.
          set zTrimK to zBaseK+1.4.
        }
        set zeroRunK to zeroPressK. set seekK to false.
        set zeroLockK to false. set levelTimeK to 0. set lockSinceK to 0.
        set streakK to 0. set bestZeroK to 0. set goodPrevK to false.
        set restoreLiftK to false. set liftReasonK to "".
        set incRunK to true. set incStepK to firstIncK. set incReadyK to false.
        set incCmdK to trimK. set actionK to "INC_ARM80_I"+firstIncK.
        if zeroRunK { set firstIncK to zBaseK. set incStepK to zBaseK. set actionK to zNameK+"_ARM". }
        if cStartK {
          set cRunK to true. set cBrakeK to false. set cTimeK to 0.
          set openDragK to 0. set relitAtK to -100.
          set foldK to "READY". set unfoldK to "". set cleanSecsK to 0. set foldFaultK to "".
          set cStableK to 0. set cPrevK to false. set cReasonK to "".
          set incStepK to 3.7. set zSlopeK to 0.10. set zTrimK to 3.95.
          set actionK to "CR_ARM".
        }
      }
    } else { set alertK to "AUTO: "+panResultK. }
  }
  if panStageK<>"ARM_ACCEL" and panStageK<>"ACCEL" { set sweepK to false. }
  if not cRunK and not cBrakeK {
    set cReasonK to "". set cTimeK to 0. set cStableK to 0.
  }
  if not sweepK and cRunK {
    set lastCruiseK to panResultK.
    if liftReasonK<>"" and liftReasonK<>panResultK {
      set lastCruiseK to liftReasonK+" / "+panResultK.
    }
    set autoRecK to false. set recExitK to -100.
    set recAirK to false. set recReturnK to false. set recStableK to 0.
    set cleanFastK to false. set cleanBackK to "". set cleanRefK to 100.
    set cRunK to false. set cBrakeK to returningK. set cReasonK to panResultK.
  }
  if not sweepK and incRunK {
    set winStageK to 0. set winRowsK to list(). set winGoodK to 0. set winAbsK to 0.
    if returningK and incReadyK { set incOutK to incCmdK. }
    set restoreLiftK to false.
    set fineStepK to false. set zPauseK to false.
    set zeroRunK to false. set seekK to false. set goodPrevK to false.
    set firstIncK to 0. set incRunK to false. set incReadyK to false. set incStepK to 0. set incCmdK to 0.
  }
  // Cancellation, a controller veto or recovery always wins over a latched zero.
  if not zeroRunK or not seekK or restoreLiftK or not hoverK or not activeK or
     panStageK<>"ACCEL" or exitK or stopK or faultK<>"" or whyK<>"" {
    set zeroLockK to false.
  }
  if not restoreLiftK {
    set cLiftBiasK to 0.
    set levelTimeK to 0. set levelPrevK to false.
    set restoreLimitK to 40. set bestRestoreGapK to 99. set bestRestoreTwK to 0.
  }
  if not returningK { set incOutK to 0. }
  if panStageK<>"ARM_ACCEL" and panStageK<>"ACCEL" { set rejoinK to false. }
  if exitK or stopK or (activeK and faultK <> "") {
    if activeK {
      if stopK {
        set cmdK to 0.
        set ship:control:pilotmainthrottle to 0.
        set actionK to "CONTACT".
        set alertK to "En tierra. Gas a cero".
        brakes on.
        if not spoolK {
          set alertK to "LANDED - BRAKES ON".
        }
        if spoolK { set actionK to reasonK. set alertK to reasonK+" gas 0". }
      } else {
        set actionK to "RELEASE".
        set alertK to "Manual " + faultK.
      }
      if stopK {
        set prepK to "COOL". set prepAtK to nowK.
  
        if fanOnK { fanMotorK:shutdown(). }
        if jetOnK { jetMotorK:shutdown(). }
      } else if airManualK {
        set actionK to "CR_MANUAL_"+foldFaultK.
        set alertK to "MANUAL PANTHER / "+foldFaultK.
      } else {
        // Transfer both engines to the stock lever at the last commanded setting.
        set ship:control:pilotmainthrottle to cmdK.
        fanModK:doaction("Toggle Independent Throttle",true).
        jetModK:doaction("Toggle Independent Throttle",true).
        set mainModeK to true. set auxOwnedK to false.
      }
      if hoverK { unlock steering. sas on. }
    }
    set activeK to false. set riseK to false. set spoolK to false.
    set hoverK to false.
    set landK to false.
    set rateK to 0.
  } else if not activeK {
    if airPressK {
      if airDenyK<>"" {
        set alertK to airDenyK. set actionK to "CR_DENIED".
      } else {
        // Only claim the zeroed AUX pair after an explicit airborne request.
        set autoRecK to false. set recExitK to -100.
        set auxOwnedK to true. set recAirK to true. set recStableK to 0. set recReturnK to false.
        set rollGuidedK to false. set cleanPausedK to false. set climbTrimK to 0.
        set activeK to true. set hoverK to true. set cRunK to true. set sweepK to true.
        set incRunK to true. set incReadyK to true. set zeroRunK to true. set seekK to true.
        set zeroLockK to true. set foldK to "CLEAN". set foldFaultK to "". set unfoldK to "".
        set cleanAtK to nowK. set lockSinceK to nowK. set cleanSecsK to 0. set cTimeK to 0.
        set legTimeK to nowK. set sweepTimeK to nowK. set liftReasonK to "". set restoreLiftK to false.
        set cBrakeK to false. set cReasonK to "". set rateK to 0. set rampVsK to 0.
        set targetK to aslK. set fieldAK:text to ""+round(aslK,1).
        set yawK to recTrackK. set goalYawK to yawK. set fieldDK:text to ""+round(yawK,1).
        set anchorK to ship:geoposition. set aimK to attK. set headingGapK to 0. set turnRateK to 0.
        set brakingK to false. set returningK to false. set crewSasK to false. set settlingK to false.
        set cmdK to 0. set biasK to 0.56. set neutralK to 0.56.
        set panGasK to pilotK. set dragBiasK to max(0,pilotK-0.008).
        set panStageK to "ACCEL". set pulseStartK to nowK. set panResultK to "-".
        set accelTargetK to 100. set speedGuardK to hsK+2. set zBaseK to 1.8.
        set zSlopeK to 0.10. set zTrimK to 3.95. set trimRefK to zTrimK.
        // Seed the steering target before SAS releases the loaded pitch axis.
        local recLeadK is 0.
        if abs(kspAxisK)<=1.001 and vsK<3 {
          set recLeadK to limK(2.6*max(0,kspAxisK)-0.25*dpK,1.8).
        }
        set incCmdK to limK(fpK+recLeadK,8).
        set aimK to heading(yawK,incCmdK).
        set incStepK to 3.7. set cleanFastK to true.
        set cleanGoalK to round(hsK,1). set cleanRefK to hsK. set cleanBackK to "".
        set cleanPrevK to false. set cleanWaitK to 0. set cleanTrimK to zTrimK.
        set cleanBiasK to 0.
        set openDragK to 0.355. set relitAtK to -100. set resumeAtK to nowK.
        set faultK to "". set actionK to "RECOVER_START".
        set ship:control:pilotmainthrottle to 0. lock throttle to panGasK.
        sas off. lock steering to aimK.
      }
    } else if tbK or testPressK {
      local heightK is fieldTK:text:replace(",","."):tonumber(-1).
      if not groundK { set alertK to "TO: solo en tierra". }
      else if pilotK>0.01 { set alertK to "TO: gas principal a cero". }
      else if hsK>0.5 { set alertK to "TO: detener avion". }
      else if abs(fpK)>5 { set alertK to "Pendiente pitch "+round(fpK,1)+" / max 5 deg". }
      else if abs(bankK)>5 { set alertK to "Pendiente roll "+round(bankK,1)+" / max 5 deg". }
      else if not pairK { set alertK to "Cargar X2 PARK 0.5.2+". }
      else if mainModeK { set alertK to "Primero APAGAR/PARK". }
      else if not modesK or not fieldsK { set alertK to "Revisar KFCSAux / modo". }
      else if not auxOkK and not mainModeK { set alertK to "Activar Independent VTOL". }
      else if not mechOkK { set alertK to "Revisar Open/Close y Deploy". }
      else if badK or panCountK<>2 { set alertK to "Panther OFF". }
      else if not prepReadyK and (fanOnK or jetOnK) { set alertK to "Apaga VTOL antes de preparar". }
      else if not fanModK:hasaction("Toggle Independent Throttle") or not jetModK:hasaction("Toggle Independent Throttle") {
        set alertK to "Revisar throttle independiente".
      }
      else if heightK<15 or heightK>250 { set alertK to "TO radar 15 a 250 m". }
      else if vvK < -5 or vvK>10 or vvK=0 { set alertK to "TO: VS positiva hasta 10". }
      else if not testPressK and (not sas or (sasmode<>"STABILITYASSIST" and sasmode<>"STABILITY")) {
        sas on.
        brakes on.
        set pendingK to true. set armTimeK to nowK.
        set actionK to "ARM_SAS". set alertK to "Activando SAS".
      } else if not prepReadyK {
        brakes on. gear on.
        set testOnlyK to testPressK.
        set auxOwnedK to true.
        if mainModeK {
          fanModK:doaction("Toggle Independent Throttle",true).
          jetModK:doaction("Toggle Independent Throttle",true).
          set mainModeK to false.
        }
        if doorStateK="CLOSED" { doorModK:doevent("Open"). }
        if edgarStateK="FWD" { nozzleK:setfield("Deploy",true). }
        set prepK to "DEPLOY". set prepAtK to nowK.
        set actionK to "PREP".
      } else {
        brakes on.
        set touchK to 0.
        set basePitchK to fpK. set peakPitchK to 0.
        set speedK to abs(vvK).
        set baseAltK to aslK. set baseRadarK to hK.
        set flatK to 0.
        set fanScaleK to 1.
        set jetScaleK to 1.
        set settledK to 0.
        set plateauK to 0.
        set earlyK to false.
        set readyK to false.
        set neutralK to min(0.89,max(0.35,1/max(0.01,fullK))).
        set toStageK to "RAMP".
        set targetK to aslK-hK+heightK.
        set fieldAK:text to ""+round(targetK,1).
        set sinceK to nowK.
        set spoolDtK to 0.
        set cmdK to 0.06.
        set rateK to 0.
        set activeK to true.
        set riseK to true.
        set spoolK to true.
        set actionK to "START".
        set auxOwnedK to true.
      }
      if prepReadyK and not activeK {
        set pendingK to false. set prepK to "COOL". set prepAtK to nowK.
        set actionK to "ABORT_PREP".
      }
    } else if captureK or directK {
      if groundK or hK<10 or hK>250 { set alertK to "Captura a 10-250 m radar". }
      else if faultK<>"" { set alertK to faultK. }
      else if not pairK or not bothMainK or not alignedK or not mainModeK { set alertK to "Requiere VTOL manual". }
      else if not fanOnK or not jetOnK or panOnK>0 or badK { set alertK to "Revisar motores VTOL". }
      else if pilotK<0.35 or pilotK>0.85 { set alertK to "Gas manual 35-85%". }
      else if directK and hoverGateK="UNAVAILABLE" { set alertK to denyK. }
      else if not directK and (abs(vsK)>3 or hsK>6) {
        set alertK to "ALT: V max 3 y H max 6 m/s".
      } else {
        // Copy both lever values before releasing the stock lever. Roll back a partial switch.
        fanModK:doaction("Toggle Independent Throttle",true).
        jetModK:doaction("Toggle Independent Throttle",true).
        local leverPctK is round(pilotK*100,2).
        if independentK(fanModK) and independentK(jetModK) and fanModK:hasfield("KFCS AUX") and jetModK:hasfield("KFCS AUX") {
          fanModK:setfield("KFCS AUX",leverPctK).
          jetModK:setfield("KFCS AUX",leverPctK).
          set fanReadK to fanModK:getfield("KFCS AUX").
          set jetReadK to jetModK:getfield("KFCS AUX").
          set tookGasK to abs(fanReadK-leverPctK)<=0.05 and abs(jetReadK-leverPctK)<=0.05.
        }
        if not tookGasK {
          if independentK(fanModK) { fanModK:doaction("Toggle Independent Throttle",true). }
          if independentK(jetModK) { jetModK:doaction("Toggle Independent Throttle",true). }
          set alertK to "AUX sin confirmar: MANUAL". set actionK to "CAPTURE_ABORT".
        } else {
          set cmdK to pilotK. set biasK to cmdK.
          set targetK to aslK. set fieldAK:text to ""+round(aslK,1).
          set rateK to 0. set rampVsK to 0.
          set touchK to 0. set activeK to true.
          set actionK to "CAPTURE".
          set auxOwnedK to true. set mainModeK to false.
          set ship:control:pilotmainthrottle to 0.
          if directK {
            set yawK to hdgK. set goalYawK to yawK.
            set fieldDK:text to ""+round(yawK,1).
            set hRefK to v(0,0,0). set aimK to attK.
            set anchorK to ship:geoposition.
            set brakingK to true. set returningK to false.
            set hoverK to true. set crewSasK to false.
            set settlingK to true. set settledTimeK to 0. set captureStartK to nowK.
            set biasK to max(0.28,min(0.90,1/fullK)).
            set actionK to "DIRECT_HOVER".
            set rescueK to extendedK. set rescueBrakeK to extendedK.
            set levelingK to rescueK.
            if rescueK { set actionK to "RECOVERY_START". }
            sas off. lock steering to aimK.
          }
        }
      }
    } else if hbK or lbK or abK or vbK { set alertK to "Primero VTOL MANUAL o ALT". }
  } else if not groundK {
    if riseK and not hoverK and hK>=5 {
      if hsK<=6 and abs(fpK)<=5 and abs(bankK)<=5 {
        set hoverK to true.
        set yawK to hdgK.
        set goalYawK to yawK.
        set fieldDK:text to ""+round(yawK,1).
        set hRefK to v(0,0,0).
        set aimK to attK.
        set anchorK to ship:geoposition.
        set brakingK to true.
        set actionK to "AUTOHOVER".
        sas off.
        lock steering to aimK.
      } else {
        set riseK to false.
        set targetK to aslK.
        set alertK to "TO: revisar deriva. ALT + SAS".
        set actionK to "ABORTTO".
      }
    }
    // Latch the diversion. MANUAL and EXIT are handled before this block.
    if whyK<>"" { set crewSasK to true. }
    if hoverK and whyK="" { set crewSasK to false. }
    if lowFuelK and not warnedK {
      set warnedK to true.
      set actionK to "LF_LOW".
    }
    // A slow pilot-selected LAND must also fit the remaining fuel budget.
    if landK and not emergencyK and fuelLfK<=triggerLfK {
      set emergencyK to true.
      set actionK to "LF_LAND".
    }
    if not emergencyK and fuelLfK<=triggerLfK and not landK and (not riseK or hK>=5) {
      set emergencyK to true.
      set actionK to "LF_EMERGENCY".
      set brakingK to true.
      set goalYawK to yawK.
      set riseK to false.
      set rateK to 0.
      set targetK to aslK.
    }
    if emergencyK {
      if landK {
        set speedK to 5.
        if fieldVK:text<>"-5" { set fieldVK:text to "-5". }
      }
      set captureK to false. set abK to false. set vbK to false.
      set lbK to false.
      if not gear { gear on. }
      if not landK and whyK="" {
        if not hoverK and not crewSasK and hsK<=6 and hK>=10 and abs(fpK)<=5 and abs(bankK)<=5 {
          set hbK to true.
        }
        if hoverK and hsK<=0.6 and abs(vsK)<=1.5 and hK<=250 and abs(fpK)<=5 and abs(bankK)<=5 {
          set hbK to false.
          set lbK to true.
        }
        if hK>250 { set targetK to aslK-hK+247. }
      }
    }
    if hbK and riseK and not hoverK { set hbK to false. set alertK to "HOVER automatico a 5 m". }
    if hbK and hoverK and whyK="" {
      set hbK to false.
      set alertK to "HOVER ya activo".
      set actionK to "HOVER_ALREADY".
    }
    if hbK or whyK<>"" {
      set riseK to false.
      if hoverK {
        unlock steering.
        sas on.
        set hoverK to false.
        set landK to false.
        set rateK to 0.
        set targetK to aslK.
        set actionK to whyK.
        if alertK="" { set alertK to "SAS activo. HOVER apagado". }
      } else if hsK>10 or hK<10 or abs(fpK)>10 or abs(bankK)>10 {
        if hsK>10 { set alertK to "H "+round(hsK,1)+" > 10 m/s". }
        else if hK<10 { set alertK to "Radar "+round(hK,1)+" < 10 m". }
        else if abs(fpK)>10 { set alertK to "Pitch "+round(fpK,1)+" fuera +/-10". }
        else { set alertK to "Roll "+round(bankK,1)+" fuera +/-10". }
      } else {
        set yawK to mod(360+arctan2(vdot(attK:forevector,heading(90,0):forevector),vdot(attK:forevector,heading(0,0):forevector)),360).
        set goalYawK to yawK.
        set fieldDK:text to ""+round(yawK,1).
        set hRefK to v(0,0,0).
        set aimK to attK.
        set anchorK to ship:geoposition.
        set brakingK to true.
        set hoverK to true.
        set actionK to "HOVER".
        sas off.
        lock steering to aimK.
      }
    } else if captureK {
      set riseK to false.
      set targetK to aslK.
      set rateK to 0.
      set landK to false.
      set actionK to "CAPTURE".
    } else if lbK {
      if not hoverK or hsK>0.6 or abs(vsK)>1.5 or hK>250 {
        set alertK to "LAND: HOVER, H<=0.6, V<=1.5, <=250 m".
      } else {
        set riseK to false. set landK to true.
        set speedK to min(5,abs(fieldVK:text:replace(",","."):tonumber(1))).
        if emergencyK { set speedK to 5. }
        set rampVsK to limK(vsK,5).
        if speedK=0 { set speedK to 1. }
        set fieldVK:text to ""+(-speedK).
        set goalYawK to yawK.
        set anchorK to ship:geoposition.
        set brakingK to false.
        set rateK to 0.
        set actionK to "LAND".
        if emergencyK { set actionK to "LF_LAND". }
      }
    } else if abK {
      local avK is fieldAK:text:replace(",","."):tonumber(-9999).
      if avK-aslK+hK < 12 or avK-aslK+hK > 250 {
        set alertK to "ALT ASL: 12-250 m sobre terreno".
      } else {
        set landK to false.
        set rateK to 0.
        set riseK to false. set targetK to avK.
        set actionK to "SETALT".
      }
    } else if vbK {

      if abs(vvK)>5 and not (riseK and vvK>5 and vvK<=10) { set alertK to "VS +/-5, TO hasta +10". }
      else if (landK or riseK) and vvK<>0 {
        set speedK to abs(vvK).
        if landK {
          set fieldVK:text to ""+(-speedK).
        }
        set actionK to "SETSPEED".
      }
      else {
        set landK to false.
        set riseK to false. set rateK to vvK.
        set targetK to aslK.
        set actionK to "SETVS".
      }
    }
  }
  if settlingK and (not activeK or not hoverK or groundK or landK or emergencyK or
      actionK="SETALT" or actionK="SETVS" or actionK="CAPTURE") {
    set settlingK to false.
  }
  if spoolK {
    set neutralK to min(0.89,max(0.35,1/max(0.01,fullK))).
    set lastGasK to cmdK.
    set liftCapK to min(0.9,neutralK+min(0.025,0.025*speedK)).
    local stageGasK is min(0.58,neutralK-0.04).
    if spoolDtK<=0 {
      set settledK to 0.
    } else if earlyK {
      set toStageK to "MOTION".
      set demandK to min(speedK,0.65).
      local movingGasK is neutralK+limK(0.032*(demandK-vsK),0.025).
      set cmdK to min(0.90,cmdK+limK(movingGasK-cmdK,0.035*spoolDtK)).
    } else if not readyK and cmdK<stageGasK {
      set cmdK to min(stageGasK,cmdK+spoolDtK*0.075).
    } else if not readyK {
      set toStageK to "STABLE".
      set plateauK to plateauK+spoolDtK.
      if abs(fanK-prevFanK)<1.5*spoolDtK and abs(jetK-prevJetK)<1.5*spoolDtK and jetK>1 and fanK>1 {
        set settledK to settledK+spoolDtK.
      } else { set settledK to 0. }
      if plateauK>=4 and settledK>=1.2 {
        set fanScaleK to fanK/max(0.01,fanNomK*cmdK).
        set jetScaleK to jetK/max(0.01,jetNomK*cmdK).
        set readyK to true.
        set actionK to "STABLE_RPM".
      }
    } else {
      // Stop the faster ramp at predicted TWR 0.90 even if actual thrust lags.
      local fastGasK is min(liftCapK,0.90*neutralK).
      if cmdK<fastGasK and twK<0.90 and deltaK<1 and abs(bankK)<2 {
        set toStageK to "FAST".
        set cmdK to min(fastGasK,cmdK+0.035*spoolDtK).
      } else {
        set toStageK to "LIFT".
        set cmdK to min(liftCapK,cmdK+0.006*spoolDtK).
      }
    }
    set prevFanK to fanK.
    set prevJetK to jetK.
    if vbK and vvK>=-5 and vvK<=10 and vvK<>0 { set speedK to abs(vvK). set actionK to "SETSPEED". }
    else if vbK { set alertK to "En pista: MANUAL para parar". }
  }
  if panStageK<>"ACCEL" { set turnRateK to 0. set rollOutUntilK to 0. set rollGuidedK to false. }
  local stickTurnK is panStageK="ACCEL" and abs(rk)>0.05.
  if newHeadingK and not stickTurnK { set rollGuidedK to false. }
  // Only release BRAKES when KFCS deployed them in flight. A pilot release overrides the current cycle.
  local wantAirBrakeK is activeK and hoverK and not groundK and not landK and not spoolK and
    (returningK or (panStageK="ACCEL" and not cleanFastK and hsK>accelTargetK+2)).
  if not wantAirBrakeK { set brakeOverrideK to false. }
  if brakeOwnedK and not brakes { set brakeOwnedK to false. set brakeOverrideK to true. }
  if brakeOwnedK and (not wantAirBrakeK or hsK<=9) {
    if not groundK and not stopK { brakes off. }
    set brakeOwnedK to false.
  }
  if wantAirBrakeK and not brakeOwnedK and not brakeOverrideK and not brakes and hsK>15 and
    (returningK or hsK>=accelTargetK+8) {
    brakes on. set brakeOwnedK to true.
  }
  local horizK is "SAS".
  if not hoverK or landK { set returningK to false. }
  if not settlingK { set rescueK to false. set levelingK to false. }
  if levelingK and angleMaxK<5 and slewAttK<6 { set levelingK to false. }
  if not hoverK { set hRefK to v(0,0,0). }
  if hoverK and not groundK {
    local movingK is not rescueK and not rescueBrakeK and (abs(pk)>0.05 or abs(yk)>0.05) and not landK and not emergencyK.
    // Roll input overrides the selected heading. Use the shortest turn.
    if not recAirK and not rescueK and not landK and not emergencyK {
      if stickTurnK {
        set rollGuidedK to true.
        set goalYawK to mod(yawK+360+rk*15,360).
      } else if abs(rk)>0.05 and panStageK<>"ARM_ACCEL" {
        set goalYawK to mod(yawK+360+rk*8*dtK,360).
        set fieldDK:text to ""+round(goalYawK,1).
      }
      local turnK is mod(goalYawK-yawK+540,360)-180.
      if panStageK="ACCEL" {
        // Ramp in and roll out on the shortest arc. Slow the heading reference
        // when velocity lags the turn or steering falls behind the command.
        local steerLagK is abs(mod(yawK-hdgK+540,360)-180).
        local followK is max(0,min(1,(6-steerLagK)/3)).
        if turnK*crossSpeedK<0 { set followK to min(followK,max(0,(1.25-abs(crossSpeedK))/0.65)). }
        local desiredRateK is limK(0.45*turnK,maxTurnK*followK).
        if rollGuidedK {
          set desiredRateK to 0.
          if stickTurnK { set desiredRateK to rk*maxTurnK*followK. }
          // Slew to level on release and capture the resulting heading.
          set turnK to turnRateK*turnDtK.
          if stickTurnK { set turnK to rk*15. }
        }
        set turnRateK to turnRateK+limK(desiredRateK-turnRateK,1.3*turnDtK).
        if turnRateK*turnK<0 { set turnRateK to 0. }
        set turnRateK to limK(turnRateK,abs(turnK)/turnDtK).
        if not rollGuidedK and abs(turnK)<0.1 { set turnRateK to turnK/turnDtK. }
        set yawK to mod(yawK+360+turnRateK*turnDtK,360).
        if rollGuidedK {
          set goalYawK to yawK.
          set fieldDK:text to ""+round(goalYawK,1).
          if not stickTurnK and abs(turnRateK)<0.01 { set rollGuidedK to false. }
        }
        set turningK to abs(turnK)>0.1 or abs(headingGapK)>1 or abs(turnRateK)>0.1.
        if abs(turnRateK)>0.1 { set rollOutUntilK to nowK+2. }
        if abs(turnRateK)>0.1 and hsK>1 { set turnRadiusK to 57.29578*hsK/abs(turnRateK). }
      } else {
        set yawK to mod(yawK+360+limK(turnK,8*dtK),360).
      }
    }
    local frontK is heading(yawK,0):forevector.
    local rightK is heading(yawK+90,0):forevector.
    local wantK is v(0,0,0).
    set horizK to "HOLD".
    if panStageK="ACCEL" {
      set horizK to ""+accelTargetK+" m/s".
      set wantK to accelTargetK*frontK.
      if cleanFastK { set wantK to cleanRefK*frontK. set horizK to round(hsK,1)+" m/s". }
    } else if movingK {
      set brakingK to true.
      local stickK is yk*rightK-pk*frontK.
      local strengthK is min(1,(stickK:mag-0.05)/0.95).
      set wantK to hMaxK*strengthK*stickK:normalized.
      set horizK to "MOVE".
    } else if brakingK {
      set horizK to "FRENO".
      if hsK<0.15 and hRefK:mag<0.1 {
        set anchorK to ship:geoposition.
        if returningK { set actionK to "ACCEL_HOLD". set returningK to false. }
        set brakingK to false.
      }
    } else {
      local dispK is vxcl(vertK,anchorK:position).
      set wantK to 0.16*dispK.
      if not landK and dispK:mag<2 { set wantK to (0.20-0.02*dispK:mag)*dispK. }
      if wantK:mag>min(1,hMaxK) { set wantK to min(1,hMaxK)*wantK:normalized. }
    }
    // Limit the vector change, including diagonal motion and reversals.
    if movingK or brakingK {
      set hRefK to vxcl(vertK,hRefK).
      if not movingK and hRefK:mag>hsK { set hRefK to velK. }
      local stepHK is wantK-hRefK.
      local slewHK is 0.55*dtK.
      if not movingK { set slewHK to 0.75*dtK. }
      if stepHK:mag>slewHK { set hRefK to hRefK+slewHK*stepHK:normalized. }
      else { set hRefK to wantK. }
    } else { set hRefK to wantK. }
    local accK is 0.52*(hRefK-velK).
    local noseK is limK(trimK-5.84*vdot(accK,frontK),4).
    if panStageK="ACCEL" {
      // Let jets accelerate, use pitch for fine speed control near the selected speed.
      local speedErrK is alongK-accelTargetK.
      local fastPitchK is min(1,max(0,(hsK-60)/20)).
      local pitchFineK is 2.4*speedErrK.
      if fastPitchK>0 {
        local quietK is 0.45*(speedErrK-limK(speedErrK,0.15)).
        set pitchFineK to pitchFineK+fastPitchK*(quietK-pitchFineK).
      }
      set noseK to limK(trimK+max(-0.4,pitchFineK),4).
    }
    // Reduce pitch-up at high speed while the wings unload the VTOL pair.
    if hsK>30 and (panStageK="ACCEL" or returningK) {
      set noseK to min(noseK,max(2.2,4-0.09*(hsK-30))).
    }
    // Keep pitch in control through small sinks. AUX only assists a worsening sink.
    set zPitchHoldK to false.
    set zFineK to fastZK and seekK and not restoreLiftK and not zeroLockK and wingRunK and
      liveAuxK and validAccK and not landK and not emergencyK and abs(hsK-accelTargetK)<=0.8.
    if zFineK {
      local sinkNeedK is max(0,(-vsK-0.32)/0.23).
      local lowNeedK is max(0,(targetK-aslK-1.5)/1.5).
      if cRunK {
        set sinkNeedK to max(0,(-vsK-0.50)/0.55).
        set lowNeedK to max(0,(targetK-aslK-2)/3).
      }
      if vsK< -0.10 and verticalAccK<0.08 {
        set zAssistK to min(1,max(sinkNeedK,lowNeedK)).
      }
      set zPitchHoldK to zAssistK>0.
      set zPauseK to false.
    } else if fastZK and wingRunK and not restoreLiftK and not zeroLockK and (fineStepK or seekK) {
      if vsK< -0.15 or not validAccK { set zPauseK to true. }
      else if vsK>= -0.05 and verticalAccK>= -0.08 { set zPauseK to false. }
      if seekK or (zPauseK and not wingOnlyK) { set zPitchHoldK to true. }
    } else { set zPauseK to false. }
    // Panther speed loop alone controls speed while measuring pitch response.
    if incRunK and panStageK="ACCEL" {
      if not incReadyK and abs(alongK-accelTargetK)<=0.5 and abs(vsK)<0.4 and
         (not cRunK or abs(aslK-targetK)<1.5) {
        set incReadyK to true. set incCmdK to trimK. set legTimeK to nowK.
        set actionK to "INC_I"+incStepK.
        if cRunK { set actionK to "CR_TRANSFER". }
      }
      if incReadyK {
        if restoreLiftK or seekK or (abs(vsK)<0.45 and abs(alongK-accelTargetK)<1) {
          // A80 I1-I3 logs show about 4-5 percentage points of extra gas per degree.
          local pitchStepK is limK(incStepK-incCmdK,0.08*gasDtK).
          if wingRunK and incCmdK>=zBaseK { set pitchStepK to limK(incStepK-incCmdK,0.055*gasDtK). }
          if cRunK and not seekK and not restoreLiftK {
            if incCmdK>=3.3 { set pitchStepK to limK(pitchStepK,0.04*gasDtK). }
            if vsK>0.22 or (aslK-targetK>1.6 and vsK>0) or not validAccK { set pitchStepK to 0. }
          }
          if seekK and not restoreLiftK {
            // Search near the measured trim; trade pitch for altitude once AUX is idle.
            local wantVsK is limK(0.10*(targetK-aslK),0.18).
            if cRunK {
              // Slow trim adaptation; damp measured acceleration before the VS reverses.
              set wantVsK to limK(0.06*(targetK-aslK),0.14).
              if not cleanFastK and validAccK and (zeroLockK or wingOnlyK) {
                set trimRefK to max(zTrimK-0.32,min(zTrimK+0.18,trimRefK+0.018*gasDtK*(wantVsK-vsK))).
              }
            } else if wingOnlyK and validAccK {
              set trimRefK to min(zTrimK+0.12,max(zTrimK-0.33,trimRefK+0.08*gasDtK*(wantVsK-vsK))).
            }
            local balanceK is trimRefK+0.65*(wantVsK-vsK)-0.25*limK(verticalAccK,0.4).
            if fastZK and not zeroLockK {
              // Use the last measured plateau to approach wing-only trim.
              set balanceK to trimRefK-min(0.38,cmdK/zSlopeK)+0.38*(wantVsK-vsK)-0.18*limK(verticalAccK,0.4).
            }
            if zeroLockK {
              // Slow pitch loop: no vertical throttle corrections inside the lock.
              set balanceK to trimRefK+0.42*(wantVsK-vsK)-0.15*limK(verticalAccK,0.4).
            }
            if cRunK {
              local liftOffsetK is min(0.55,cmdK/zSlopeK).
              set balanceK to trimRefK-liftOffsetK+0.28*(wantVsK-vsK)-0.34*limK(verticalAccK,0.35).
            }
            if cRunK { set balanceK to min(zTrimK+0.22,max(zTrimK-0.65,balanceK)). }
            else { set balanceK to min(zTrimK+0.12,max(zTrimK-0.38,balanceK)). }
            set pitchStepK to limK(balanceK-incCmdK,0.075*gasDtK).
            if fastZK and not zeroLockK { set pitchStepK to limK(balanceK-incCmdK,0.055*gasDtK). }
            if cleanFastK {
              // Estimate level pitch from dynamic pressure. Adapt for fuel burn and lift error.
              local qInvK is (100/max(95,hsK))^2.
              // Signed VS request: no dead band. Taper only over the final two metres.
              local recGainK is min(1,100/max(95,hsK)).
              local heightMissK is targetK-aslK.
              local desiredClimbK is limK(0.15*heightMissK,0.30).
              // Lead the measured 30 s wave by roughly one eighth of a cycle.
              local fastMixPitchK is min(1,max(0,(hsK-150)/100)).
              local waveTimeK is 30.
              if oscPeriodK>=22 and oscPeriodK<=38 { set waveTimeK to oscPeriodK. }
              local waveGainK is fastMixPitchK*min(1,max(0,(oscVsK-0.7)/0.8)).
              local predictSecsK is 2.8+fastMixPitchK*(waveTimeK/8-2.8).
              local forecastK is vsK+predictSecsK*limK(filteredAccK,0.65).
              local trackVsK is desiredClimbK-forecastK.
              if not recAirK {
                set wingVsRefK to desiredClimbK. set wingVsNextK to forecastK.
              }
              // Learn from measured VS, keeping transient acceleration out of trim.
              local trimErrorK is desiredClimbK-vsK.
              if not recAirK and validAccK and not satNowK and abs(dpK)<0.18 and
                 abs(fpK-incCmdK)<0.55 and abs(filteredAccK)<0.45 and abs(vsK)<1.2 and
                 (abs(heightMissK)<0.5 or trimErrorK*heightMissK>0) {
                // Reduce integral action on an established wave. Preserve trim learning during acceleration.
                set cleanBiasK to limK(cleanBiasK+0.020*gasDtK*limK(trimErrorK,0.55)*recGainK*(1-0.65*waveGainK),0.45).
              }
              local levelPitchK is (cleanTrimK+0.35)*qInvK-0.35+cleanBiasK.
              // Anticipate a reversal before VS reaches zero. Suppress feedforward on overspeed.
              local arrestMixK is min(1,max(0,2*(max(abs(vsK),abs(forecastK))-0.5))).
              local climbLeadK is 0.48*desiredClimbK*recGainK.
              if desiredClimbK*forecastK>0 { set climbLeadK to climbLeadK*(1-arrestMixK). }
              local dampPitchK is 0.48*limK(dpK,0.5)*recGainK.
              local pitchScaleK is 1-0.22*fastMixPitchK-0.18*waveGainK.
              local correctionK is pitchScaleK*(climbLeadK+0.16*qInvK*limK(trackVsK,2.5))-dampPitchK.
              local pitchAimK is levelPitchK+limK(correctionK,0.52*recGainK).
              local slewPitchK is (0.18+0.12*arrestMixK)*recGainK*pitchScaleK.
              set pitchStepK to limK(limK(pitchAimK,5.4)-incCmdK,slewPitchK*gasDtK).
            } else if openingDoorsK and nowK-foldAtK>=1.8 {
              // Limit the late pitch-up that previously coincided with relight.
              set pitchStepK to limK(min(balanceK,zTrimK-0.08)-incCmdK,0.085*gasDtK).
            }
          }
          if fastZK and fineStepK and not seekK and not restoreLiftK {
            set pitchStepK to limK(pitchStepK,0.04*gasDtK).
          }
          if zPitchHoldK { set pitchStepK to 0. }
          if restoreLiftK {
            // Let the actual nose follow the reference before restoring full lift.
            set pitchStepK to limK(zBaseK-incCmdK,0.13*gasDtK).
            if zeroRunK { set pitchStepK to limK(zBaseK-incCmdK,0.11*gasDtK). }
            if fpK-incCmdK>0.35 and vsK<0.15 and (not fastZK or vsK< -0.05) { set pitchStepK to 0. }
            if vsK< -0.25 { set pitchStepK to 0. }
            if fastZK and (vsK< -0.12 or (fpK-incCmdK>0.28 and vsK<0.08)) { set pitchStepK to 0. }
          }
          if recAirK {
            // Arrest vertical motion and damp rotation before fixing an altitude.
            local recLevelK is (cleanTrimK+0.35)*(100/max(95,hsK))^2-0.35.
            if autoRecK { set recLevelK to recLevelK+cleanBiasK. }
            local recBlendK is min(1,max(0,(abs(vsK)-1.5)/5)).
            local recDampK is 0.8*limK(dpK,3)+0.32*limK(verticalAccK,3).
            local recAimK is recLevelK-limK((0.15+0.14*recBlendK)*vsK*100/max(95,hsK)+recDampK,0.6+3.4*recBlendK).
            local recStepK is min(1.8,0.24+1.1*recBlendK+0.3*max(0,abs(dpK)-0.5)).
            set pitchStepK to limK(limK(recAimK,8)-incCmdK,recStepK*gasDtK).
            if autoRecK {
              // Reduce the last correction as VS approaches zero, without chasing altitude.
              if abs(vsK)<3 {
                local settleGainK is min(1,100/max(95,hsK)).
                local settleAimK is recLevelK-limK(0.16*(vsK+1.6*limK(filteredAccK,0.8))*settleGainK^2+0.42*limK(dpK,0.5)*settleGainK,0.52*settleGainK).
                local softMixK is min(1,3-abs(vsK)).
                local softStepK is limK(settleAimK-incCmdK,0.30*settleGainK*gasDtK).
                set pitchStepK to pitchStepK+softMixK*(softStepK-pitchStepK).
              }
              // Preserve commanded pitch on entry and blend into the arrest law.
              local blendRecK is min(1,max(0,(nowK-recEntryK)/3)).
              set pitchStepK to pitchStepK*blendRecK.
            } else if nowK=resumeAtK { set pitchStepK to 0. }
          }
          set incCmdK to incCmdK+pitchStepK.
          if not cleanFastK { set dragBiasK to max(0,min(jetCeilK-0.008,dragBiasK+0.044*pitchStepK)). }
        }
        set noseK to incCmdK.
      }
    }
    if returningK and incOutK>noseK {
      set incOutK to max(noseK,incOutK-0.65*gasDtK).
      set noseK to incOutK.
    }
    // Slew from the last commanded braking pitch, not the instantaneous measured attitude.
    if rejoinK and panStageK="ACCEL" {
      local rejoinRateK is 0.38.
      if vsK< -0.35 and noseK<rejoinRefK { set rejoinRateK to 0.10. }
      if vsK>0.45 and noseK<rejoinRefK { set rejoinRateK to 0.60. }
      set rejoinRefK to rejoinRefK+limK(noseK-rejoinRefK,rejoinRateK*gasDtK).
      if abs(noseK-rejoinRefK)<0.01 and nowK-rejoinAtK>2 { set rejoinK to false. }
      set noseK to rejoinRefK.
    }
    local tiltK is limK(5.84*vdot(accK,rightK),4).
    if panStageK="ACCEL" and turningK {
      // Feed forward v*omega, then remove lateral error in the pre-step frame.
      local lateralAccelK is max(0,alongK)*turnRateK/57.29578-0.52*crossSpeedK.
      set tiltK to limK(arctan2(lateralAccelK,9.81),10).
    }
    if levelingK {
      set noseK to 0. set tiltK to 0.
      set brakingK to true. set horizK to "NIVELAR".
    }
    if recAirK { set tiltK to 0. set horizK to "RECOVER". }
    set lastNoseRefK to noseK.
    set wantedPK to noseK. set wantedBK to tiltK.
    set aimK to lookdirup(frontK+tan(noseK)*vertK,vertK+tan(tiltK)*rightK).
    if landK and (hsK>1.5 or abs(bankK)>6 or abs(fpK)>6) {
      set landK to false.
      set targetK to aslK.
      set rateK to 0.
      if emergencyK { set brakingK to true. }
      set alertK to "LAND cancelado por deriva o actitud".
      set actionK to "ABORTLAND".
    }
  }
  if not activeK or groundK or riseK { set rampVsK to limK(vsK,5). }
  local boundVsK is false.
  // Estimate usable vertical acceleration at full gas from calibrated thrust,
  // current mass and attitude. Plan with 22 percent of the excess, at most 0.4.
  local verticalMaxK is fullK*cos(fpK)*cos(bankK).
  local spareK is 9.81*(verticalMaxK-1).
  local decelK is max(0.10,min(0.40,0.22*spareK)).
  local lagSpeedK is 2.5*decelK.
  local gasCeilK is 0.90.
  local transferGasK is 0.
  local recoverK is false.
  if not activeK or groundK { set gearClimbK to false. }
  if activeK and not groundK {
    if not landK and not riseK and ((rateK<0 and hK<=14) or (rateK>0 and hK>=248)) {
      if rateK<0 { set targetK to aslK-hK+13. }
      else { set targetK to aslK-hK+249. }
      set rateK to 0.
      set actionK to "LIMIT".
    }
    // During manual capture, do not chase the altitude where HOVER was pressed.
    if settlingK {
      set targetK to aslK.
      set rampVsK to 0.
      if not levelingK and abs(vsK)<0.2 and abs(verticalAccK)<0.4 {
        set settledTimeK to settledTimeK+gasDtK.
      } else { set settledTimeK to 0. }
      if settledTimeK>=0.9 or nowK-captureStartK>18 {
        set settlingK to false. set rescueK to false. set levelingK to false.
        set fieldAK:text to ""+round(aslK,1).
        set actionK to "HOVER_ALT_LOCK".
        if settledTimeK<0.9 { set actionK to "CAPTURE_TIMEOUT". set alertK to "Freno VS: pasa a ALT". }
      }
    }
    local refK is rateK.
    if rateK = 0 { set refK to limK(0.14*(targetK-aslK),1). }
    if riseK {
      // Keep liftoff gentle, then accelerate and brake for the requested altitude.
      local climbCapK is speedK.
      if speedK>2 {
        local roomK is max(0,targetK-aslK).
        local climbBrakeK is max(1,sqrt(1+0.8*roomK)-1).
        local climbAccelK is sqrt(1+max(0,aslK-baseAltK)).
        if speedK>5 {
          local gainAltK is max(0,aslK-baseAltK).
          set climbAccelK to sqrt(1+gainAltK+2.6*max(0,gainAltK-4)).
          set climbBrakeK to max(1,sqrt(3.24+3*roomK)-1.8).
        }
        set climbCapK to min(speedK,min(climbBrakeK,climbAccelK)).
      }
      set refK to limK(0.3*(targetK-aslK),climbCapK).
      if abs(targetK-aslK)<0.4 and abs(vsK)<0.35 {
        set riseK to false.
        set actionK to "TOHOLD".
      }
    }
    if landK {
      local capK is landCapK(hK).
      // Look ahead one second if the actual descent outruns the profile.
      local excessK is max(0,-vsK-capK).
      set capK to landCapK(hK-excessK).
      // Arrive at 15 m at <=1 m/s, then keep the existing flare profile.
      local gateK is 1+lagSpeedK.
      local landSafeK is sqrt(gateK*gateK+2*decelK*max(0,hK-15))-lagSpeedK.
      set capK to min(capK,landSafeK).
      set boundVsK to capK<speedK.
      set rampVsK to rampVsK+limK(-speedK-rampVsK,0.6*dtK).
      set rampVsK to max(-capK,rampVsK).
      set refK to rampVsK.
    }
    if not landK and not riseK {
      // Solve d = 2.5*v + v*v/(2*a) for downward speed.
      // Keep the tested upward limit independent of thrust reserve.
      local downRoomK is max(0,hK-13).
      local upRoomK is max(0,249-hK).
      local lowerVsK is lagSpeedK-sqrt(lagSpeedK*lagSpeedK+2*decelK*downRoomK).
      local upperVsK is sqrt(1+0.8*upRoomK)-1.
      set rampVsK to rampVsK+limK(refK-rampVsK,0.6*dtK).
      set boundVsK to rampVsK<lowerVsK or rampVsK>upperVsK.
      set rampVsK to max(lowerVsK,min(upperVsK,rampVsK)).
      set refK to rampVsK.
    }
    // Arm only below the radar floor. Let the pilot extend gear again after retraction.
    local lowVsK is boundVsK and rateK<0 and not riseK.
    if hK<=13 { set gearClimbK to true. }
    if landK or emergencyK or lowVsK or hK<=13 or (hK<=20 and vsK<0 and not riseK) {
      if not gear { gear on. }
      if landK or emergencyK { set gearClimbK to false. }
    } else if gearClimbK and hK>13 and vsK>0 and not brakes {
      if gear { gear off. }
      set gearClimbK to false.
    }
    set demandK to refK.
    local errK is refK-vsK.
    // Estimate vertical unloading from speed and pitch, with feedback still active.
    if (panStageK="ACCEL" or returningK) and hoverK and not landK and not riseK and rateK=0 {
      // Blend the A10-A30 pitch fit into an AoA correction above 30 m/s.
      local fastMixK is max(0,min(1,(hsK-30)/15)).
      local incidenceK is fpK.
      if aoaValidK {
        set incidenceK to fpK+0.6*fastMixK*limK(aoaDegK-fpK,2).
      }
      local liftFracK is max(0,min(0.20+0.16*fastMixK+0.01*limK(max(0,hsK-60),40),hsK*hsK*(0.00006+0.000036*incidenceK))).
      // Blend into measured A60-A90 lift vs AoA. Limit extrapolation beyond the data.
      local liftBlendK is min(1,max(0,(hsK-60)/20)).
      local aeroFitK is 0.24+0.006*(hsK-60)+0.12*(incidenceK-0.85).
      // Do not chase oscillations in measured pitch and vertical velocity during I1-I5.
      if incReadyK {
        set aeroFitK to 0.24+0.006*(hsK-60)+0.12*(incCmdK-0.85)+0.025*limK(incidenceK-incCmdK,0.6).
      }
      // Scale only the incremental lift above approach trim, keeping entry continuous.
      if fastZK and incReadyK {
        set aeroFitK to aeroFitK+0.12*((accelTargetK/80)^2-1)*max(0,incCmdK-0.85).
      }
      if wingRunK and incReadyK {
        if restoreLiftK {
          set aeroFitK to aeroFitK+0.10*limK(fpK-incCmdK,1).
        }
        set aeroFitK to max(0,min(1.03,aeroFitK+0.02*max(0,incCmdK-4))).
      } else { set aeroFitK to max(0,min(0.86,aeroFitK)). }
      set liftFeedK to (0.8*liftFracK+liftBlendK*(aeroFitK-0.8*liftFracK))/max(1,verticalMaxK).
    }
    // Replace lost vertical thrust from banking, not the pitch component.
    local rollFeedK is 0.
    if panStageK="ACCEL" and abs(bankK)>1 {
      set rollFeedK to max(0,biasK-liftFeedK)*(1/cos(limK(bankK,11))-1).
    }
    set vsGainK to 0.066.
    if panStageK="ACCEL" and hoverK and rateK=0 {
      set vsGainK to 0.066-0.022*min(1,max(0,(hsK-60)/20)).
    }
    local rawK is biasK+vsGainK*errK-liftFeedK+rollFeedK.
    local dampGasK is 0.
    if validAccK and (panStageK="ACCEL" or returningK) and hoverK and not landK and rateK=0 {
      set dampGasK to min(1,max(0,(hsK-60)/20))*limK(0.017*verticalAccK,0.014).
      if incReadyK { set dampGasK to limK(0.010*verticalAccK,0.009). }
      set rawK to rawK-dampGasK.
    }
    set takeLiftK to not zeroLockK and wingRunK and incReadyK and vsK< -0.15 and errK>0.
    if takeLiftK {
      set rawK to max(rawK,min(0.15,0.06*errK+max(0,-verticalAccK)*0.02)).
    }
    if zeroLockK {
      // Freeze bias and bypass every floor, slew and vertical correction during the test.
      set cmdK to 0. set gasCeilK to 0.
    } else if zFineK {
      // Hold AUX for pitch corrections. Ramp assist from 0 to 1.6 percentage points/s.
      set takeLiftK to zAssistK>0.
      if zAssistK>0 {
        set zDeltaK to min(gasCeilK-cmdK,0.016*zAssistK*gasDtK).
      } else if cRunK and cmdK<=0.01 and abs(vsK)<=0.25 and abs(verticalAccK)<=0.14 and
                (abs(cHeightK)<1.5 or (abs(cHeightK)<=2.5 and cHeightK*vsK<0)) and
                abs(fpK-incCmdK)<0.25 and abs(bankK)<2 and abs(crossSpeedK)<0.5 and
                axesOkK and not satNowK and hK>=90 and abs(hsK-100)<=0.5 {
        // Finish the final percent over several samples. Assist retains priority.
        set zBleedK to cmdK>0.
        set zDeltaK to -min(cmdK,0.006*gasDtK).
      } else if vsK>= -0.06 and verticalAccK>= -0.10 and
                (abs(fpK-incCmdK)<0.14 or vsK>0.16) {
        set zBleedK to cmdK>0.
        set zDeltaK to -min(cmdK,0.003*gasDtK).
      }
      set cmdK to cmdK+zDeltaK.
    } else if zeroRunK and restoreLiftK and incReadyK and hoverK and not landK and not emergencyK {
      // Empirical support at 80 m/s: 0% at 5.4 deg, about 11.5% at 4 deg.
      // Blend commanded and actual pitch; do not jump to the standard 8% floor.
      local mixPitchK is 0.55*incCmdK+0.45*fpK.
      set transferGasK to zSlopeK*max(0,zTrimK+0.02-mixPitchK).
      set rawK to max(0,transferGasK+0.022*errK-0.006*limK(verticalAccK,0.6)).
      if fastZK {
        // A bounded measured correction avoids following every swing of the nose.
        set mixPitchK to incCmdK+0.45*limK(fpK-incCmdK,0.30).
        set transferGasK to zSlopeK*max(0,zTrimK-mixPitchK).
        local transferVsK is limK(0.10*(targetK-aslK),0.18).
        set rawK to max(0,transferGasK+0.022*(transferVsK-vsK)-0.006*limK(verticalAccK,0.4)).
        if cRunK and validAccK {
          // Bounded support for sustained sink while pitch unwind is paused.
          if cHeightK< -1 and vsK< -0.08 {
            set cLiftBiasK to min(0.045,cLiftBiasK+gasDtK*min(0.006,0.008*abs(vsK))).
          } else if vsK>0.05 or cHeightK>= -0.5 {
            set cLiftBiasK to max(0,cLiftBiasK-0.004*gasDtK).
          }
          set rawK to rawK+cLiftBiasK.
          // Compensate for lost wing lift only after verified deployment and ignition.
          if nowK-relitAtK<5 and liveAuxK and vsK< -0.15 and verticalAccK<0.15 {
            local lostLiftK is min(0.08,max(0,1-(hsK/100)^2)/max(1,verticalMaxK)).
            set rawK to max(rawK,lostLiftK+0.035*max(0,-vsK)).
          }
        }
      }
      local transferStepK is 0.022*gasDtK.
      if fastZK {
        set transferStepK to 0.016*gasDtK.
        if vsK>0.20 and verticalAccK>=0 { set rawK to min(rawK,cmdK). }
      }
      if vsK< -0.35 {
        set rawK to max(rawK,0.06*errK).
        set transferStepK to 0.075*gasDtK.
        // Blend recovery rate up to full authority, retaining immediate low-altitude rescue.
        if fastZK and vsK> -0.65 and aslK-targetK> -3 and hK>=60 {
          local urgencyK is min(1,max(0,(-vsK-0.35)/0.30)).
          set transferStepK to (0.016+0.059*urgencyK)*gasDtK.
        }
        set recoverK to true. set gasCeilK to 1.
      }
      // Rate-limit the first VTOL pulse while the nose is already rising.
      if cRunK and nowK-relitAtK<5 and validAccK and vsK> -1.15 and cHeightK> -6 and hK>=60 {
        if rawK>cmdK { set transferStepK to min(transferStepK,0.024*gasDtK). }
        if vsK>0.15 or (verticalAccK>0.30 and vsK> -0.3) {
          set rawK to min(rawK,max(0,cmdK-0.015*gasDtK)).
          set transferStepK to 0.025*gasDtK.
        }
      }
      set cmdK to max(0,min(gasCeilK,cmdK+limK(rawK-cmdK,transferStepK))).
    } else if tookGasK {
      // The first AUX frame must match the pilot lever exactly.
      set cmdK to pilotK.
    } else if settlingK {
      // Bounded vertical acceleration, with damping for engine lag.
      local arrestAccK is limK(-0.85*vsK-0.45*limK(verticalAccK,3),1.8).
      if vsK<0 or rescueK { set recoverK to true. set gasCeilK to 1. }
      set rawK to (1+arrestAccK/9.81)/max(0.1,verticalMaxK).
      // Remove thrust driving the motion before ramping the opposing correction.
      local hoverGasK is 1/max(0.1,verticalMaxK).
      set cmdK to hoverGasK+limK(cmdK-hoverGasK,0.08).
      if vsK<0 { set cmdK to max(cmdK,hoverGasK). }
      else { set cmdK to min(cmdK,1/max(0.1,verticalMaxK)). }
      set cmdK to max(0.28,min(gasCeilK,cmdK+limK(rawK-cmdK,0.10*gasDtK))).
    } else if riseK {
      set rawK to biasK+0.04*errK.
      set biasK to neutralK+limK(biasK-neutralK+0.002*errK*dtK,0.012).
      set rawK to neutralK+limK(rawK-neutralK,0.04).
      if speedK>5 and aslK-baseAltK>4 {
        set rawK to neutralK+limK(0.061*errK-0.022*limK(verticalAccK,3),0.105).
        set cmdK to max(0.28,min(0.90,cmdK+limK(rawK-cmdK,0.07*gasDtK))).
      } else {
        set cmdK to min(0.90,cmdK+limK(rawK-cmdK,0.035*dtK)).
      }
    } else {
      // Only a descent faster than the target may use emergency headroom.
      // Keep the steady-state bias below 90 percent even during recovery.
      set recoverK to vsK<0 and errK>0.
      if recoverK { set gasCeilK to 1. }
      local floorGasK is 0.28.
      if hoverK and (panStageK="ACCEL" or returningK) {
        set floorGasK to 0.28-0.004*limK(max(0,hsK-60),40).
      }
      if (incReadyK or incOutK>0) and hsK>50 {
        set floorGasK to max(0.08,floorGasK-0.05*max(0,max(incCmdK,incOutK)-1)).
      }
      // Release the 8% floor progressively over 4-5 degrees; never force zero.
      if wingRunK and incReadyK and liveAuxK and hsK>75 and incCmdK>=zBaseK {
        set floorGasK to max(0,0.08*(5-incCmdK)).
        if fastZK { set floorGasK to 0. }
      }
      // In steady wing flight the vertical loop supervises rather than winding up.
      local glideK is not fastZK and seekK and not restoreLiftK and liveAuxK and validAccK and
        (incCmdK>=zTrimK-0.14 or (bestZeroK>0 and incCmdK>=zTrimK-0.26)) and abs(hsK-accelTargetK)<=0.8 and vsK>= -0.15 and aslK-targetK> -1.5.
      if glideK {
        set floorGasK to 0.
        set rawK to max(0,cmdK-0.009*gasDtK).
      }
      if restoreLiftK and wingRunK and vsK>= -0.1 {
        set floorGasK to min(floorGasK,max(0,0.08*(5-fpK))).
        if vsK>0.12 { set rawK to min(rawK,cmdK). }
      }
      if not glideK and ((rawK < gasCeilK and errK > 0) or (rawK > floorGasK and errK < 0)) {
        set biasK to max(0.28,min(0.9,biasK+0.005*errK*dtK)).
      }
      local slewGasOutK is 0.09*dtK.
      if glideK { set slewGasOutK to 0.009*gasDtK. }
      if takeLiftK and rawK>cmdK { set slewGasOutK to max(slewGasOutK,0.10*gasDtK). }
      if rejoinK and rawK>cmdK and (vsK< -0.15 or (validAccK and verticalAccK< -0.25)) {
        set slewGasOutK to max(slewGasOutK,0.075*gasDtK).
      }
      // During the pitch unwind, restore vertical thrust as the airbrakes shed lift.
      if returningK and incOutK>0 and hsK>50 and rawK>cmdK and vsK< -0.15 {
        set slewGasOutK to max(slewGasOutK,0.09*gasDtK).
      }
      set cmdK to max(floorGasK,min(gasCeilK,cmdK+limK(rawK-cmdK,slewGasOutK))).
    }
  } else if not activeK { set cmdK to ship:control:pilotmainthrottle. }
  local lockFlagK is 0.
  if zeroLockK { set lockFlagK to 1. }
  set pushK to 0.
  if activeK { set pushK to cmdK. }
  else if prepK="PROBE" or prepK="DRY" { set pushK to 0.06. }
  set auxFaultK to false.
  // Recheck after toggling this cycle. An old fieldsK can be stale in either direction.
  if auxOwnedK and pairK and not mainModeK and prepK<>"M_MAIN" and fanModK:hasfield("KFCS AUX") and jetModK:hasfield("KFCS AUX") {
    local pctCmdK is round(100*max(0,min(1,pushK)),2).
    if abs(fanReadK-pctCmdK)>0.004 { fanModK:setfield("KFCS AUX",pctCmdK). }
    if abs(jetReadK-pctCmdK)>0.004 { jetModK:setfield("KFCS AUX",pctCmdK). }
    set fanReadK to fanModK:getfield("KFCS AUX").
    set jetReadK to jetModK:getfield("KFCS AUX").
    set auxFaultK to abs(fanReadK-pctCmdK)>0.05 or abs(jetReadK-pctCmdK)>0.05.
  }
  if not riseK { set toStageK to "-". }
  local phaseK is "MANUAL".
  set noteK to "Captura a 10-250 m radar".
  if parkedK and groundK and not activeK { set noteK to "TEST / VTOL MANUAL / TAKEOFF". }
  if mainModeK and groundK { set noteK to "Gas y frenos a cargo del piloto". }
  if mainModeK and not groundK { set noteK to "HOVER directo / SAS + FIJAR ALT". }
  if activeK {
    set phaseK to "ALT".
    if rateK <> 0 { set phaseK to "VS". }
    if landK { set phaseK to "LAND". }
    if riseK { set phaseK to "TAKEOFF". }
    set noteK to "VS pedida "+round(demandK,2)+" m/s".
    if phaseK="VS" {
      set noteK to "VS "+rateK+" / ref "+round(demandK,2)+" m/s".
      if boundVsK { set noteK to "Freno radar: "+round(demandK,2)+" m/s". }
    }
    if riseK { set noteK to "TO "+toStageK+" "+speedK+" m/s". }
    if phaseK="ALT" { set noteK to "ALT fija "+round(targetK,1)+" m ASL". }
    if not hoverK and hsK>10 { set noteK to "HOVER requiere H <=10 m/s". }
    if panStageK="ACCEL" {
      set phaseK to "ACCEL". set noteK to "HOVER para frenar y fijar posicion".
    } else if hoverK { set horizK to "HOVER "+horizK. }
    if returningK { set noteK to "Frenando / RESUME para acelerar". }
    if settlingK {
      set phaseK to "CAPTURA".
      set noteK to "Freno VS "+round(vsK,2)+" m/s / fijar al parar".
    }
  }
  set cStateK to "OFF".
  if cBrakeK and (not returningK or panStageK="ACCEL") { set cBrakeK to false. }
  if cBrakeK { set cStateK to "BRAKE". }
  if cRunK {
    set phaseK to "CRUISE". set cStateK to "ACCEL".
    if incReadyK { set cStateK to "TRANSFER". }
    if seekK { set cStateK to "TRIM". }
    if zeroLockK { set cStateK to "WING". set cTimeK to max(0,nowK-lockSinceK). }
    if foldK<>"READY" { set cStateK to foldK. }
    if cleanFastK and cleanBackK<>"" { set cStateK to "DECEL". }
    if recAirK { set phaseK to "RECOVER". set cStateK to "RECOVER". }
    if restoreLiftK { set cStateK to "RESTORE". set cReasonK to liftReasonK. }
  }
  // Time-weighted aerodynamic support on straight, steady ACCEL legs.
  // Sliding 15 s window, weighted by actual elapsed time, for incidence only.
  local incValidK is false.
  set winPassK to false.
  if cRunK {
    set sampleRunK to 0. set aeroSumK to 0.
  } else if incRunK {
    local usableK is not seekK and not restoreLiftK and incReadyK and panStageK="ACCEL" and not turningK and aeroValidK and aoaValidK and
      sampleSpeedK=accelTargetK and abs(incCmdK-incStepK)<=0.001 and sampleDtK>0 and sampleDtK<=1.
    if not usableK or winStageK<>incStepK {
      set winRowsK to list(). set winGoodK to 0. set winAbsK to 0.
      set sampleRunK to 0. set aeroSumK to 0. set winStageK to incStepK.
    }
    if usableK {
      set incValidK to abs(fpK-incStepK)<=0.35 and abs(vsK)<=0.4 and abs(alongK-accelTargetK)<=0.5 and
        abs(aslK-targetK)<=1.5 and abs(bankK)<=2 and abs(crossSpeedK)<=0.5.
      local okTimeK is 0.
      if incValidK { set okTimeK to sampleDtK. }
      winRowsK:add(list(sampleDtK,okTimeK,abs(vsK)*sampleDtK,aeroPctK*sampleDtK)).
      set sampleRunK to sampleRunK+sampleDtK.
      set winGoodK to winGoodK+okTimeK.
      set winAbsK to winAbsK+abs(vsK)*sampleDtK.
      set aeroSumK to aeroSumK+aeroPctK*sampleDtK.
      until sampleRunK<15 {
        local oldestK is winRowsK[0].
        if sampleRunK-oldestK[0]<15 { break. }
        set sampleRunK to sampleRunK-oldestK[0].
        set winGoodK to winGoodK-oldestK[1].
        set winAbsK to winAbsK-oldestK[2].
        set aeroSumK to aeroSumK-oldestK[3].
        winRowsK:remove(0).
      }
      set winPassK to incValidK and sampleRunK>=15 and winGoodK>=0.8*sampleRunK and winAbsK<=0.25*sampleRunK.
    }
  } else if panStageK<>"ACCEL" or sampleSpeedK<>accelTargetK or turningK or not aeroValidK or
     sampleDtK<=0 or sampleDtK>1 or abs(alongK-accelTargetK)>0.5 or abs(vsK)>0.25 or
     abs(aslK-targetK)>1 or abs(bankK)>2 or abs(crossSpeedK)>0.5 {
    set sampleRunK to 0. set aeroSumK to 0.
  } else {
    set sampleRunK to sampleRunK+sampleDtK.
    set aeroSumK to aeroSumK+aeroPctK*sampleDtK.
    if sampleRunK>=10 {
      set noteK to "ESTABLE "+round(sampleRunK,0)+"s / Aero media "+round(aeroSumK/sampleRunK,1)+"%".
    } else { set noteK to "Recta estable "+floor(sampleRunK)+"/10 s". }
  }
  set sampleSpeedK to accelTargetK.
  if not activeK { set emergencyK to false. }
  if agManualK and alertK="" { set alertK to "AG2 MANUAL". }
  if doneK { set phaseK to "EXIT". }
  if alertK<>"" and actionK="" { set actionK to "NOTICE". }
  if alertK<>"" { set msgK to alertK. set endMsgK to nowK+3. }
  if nowK<endMsgK { set noteK to msgK. }
  set modeK:text to phaseK+" / "+horizK+"   Gas "+round(cmdK*100,1)+"%".
  set infoK:text to "ASL "+round(aslK,1)+" m    Radar "+round(hK,1)+" m".
  if slowUiK or actionK<>"" {
  local navTextK is "H max "+hMaxK+" m/s   HDG "+round(hdgK,1).
  if panStageK="ACCEL" { set navTextK to "V obj "+accelTargetK+" m/s   HDG "+round(hdgK,1). }
  if cleanFastK { set navTextK to "V ref "+round(cleanRefK,1)+" m/s   HDG "+round(hdgK,1). }
  if hoverK { set navTextK to navTextK+" > "+round(goalYawK,1). }
  if turningK {
    set navTextK to "HDG "+round(hdgK,1)+" > "+round(goalYawK,1).
    if turnRadiusK>0 { set navTextK to navTextK+"   R ~"+round(turnRadiusK,0)+" m". }
  }
  if returningK { set navTextK to "FRENO   HDG "+round(hdgK,1). }
  set navLabelK:text to navTextK.
  local brakeTextK is "Freno ~".
  if hsK>90 or (hsK>31 and not calibratedK) { set brakeTextK to "Extrap ~". }
  set stopInfoK:text to brakeTextK+round(stopMetersK,0)+" m / "+round(stopSecsK,1)+" s   VTOL ~"+round(vtolShareK,1)+"%".
  set ratesK:text to "V "+round(vsK,2)+"  H "+round(hsK,2)+" m/s   "+round(tripMetersK/1000,2)+" km".
  set powerK:text to "Fan "+round(fanK,1)+"   Edgar "+round(jetK,1)+" kN".
  set twrLabelK:text to "TWRv ~"+round(twK,2)+"  90% ~"+round(estK,2).
  if aeroValidK { set twrLabelK:text to "Aero ~"+round(aeroPctK,1)+"%   TWRv ~"+round(twK,2). }
  if aeroValidK and aoaValidK {
    set twrLabelK:text to "AoA "+round(aoaDegK,1)+" deg  Aero ~"+round(aeroPctK,1)+"%  "+round(aeroForceK,1)+" kN".
  }
  if not activeK and estK<1 { set twrLabelK:text to "TWRv ~"+round(twK,2)+"  TWR bajo (est.)". }
  local reserveTxtK is "Reserva vertical est. "+round(spareK,2)+" m/s^2".
  if not fanOnK or not jetOnK { set reserveTxtK to "Reserva vertical: --". }
  else if recoverK and cmdK>0.90 { set reserveTxtK to "RECUP "+round(100*cmdK,1)+"%   "+round(spareK,2)+" m/s^2". }
  else if spareK<=0 { set reserveTxtK to "Sin reserva vertical (est.)". }
  set reserveLabelK:text to reserveTxtK.
  }
  if activeK and lowFuelK and nowK>=endMsgK { set noteK to "AVISO: reserva de combustible". }
  if emergencyK {
    set noteK to "RESERVA: estabilizando".
    if not hoverK { set noteK to "RESERVA: activar HOVER". }
    if landK { set noteK to "LAND EMERGENCIA - MANUAL sale". }
  }
  if nowK<warpUntilK and not emergencyK and alertK="" { set noteK to "Time warp cancelado: 1x". }
  // Keep the warning lit independently of the three-second message timer.
  if actionK="RELEASE" or actionK:contains("ABORT") { set redUntilK to nowK+3. }
  local lampStateK is "NORMAL".
  local bannerK is "VTOL".
  local colorK is "#72EF9E".
  if not activeK { set bannerK to "MANUAL". }
  if cleanFastK { set stopInfoK:text to "VTOL cerrado / apertura a 100 m/s". }
  if cleanFastK and oscPeriodK>0 {
    set stopInfoK:text to "OSC "+round(oscPeriodK,1)+"s  P-P "+round(oscSpanK,1)+"m  VS "+round(oscVsK,2).
  }
  set manualVtolBtnK:text to "VTOL MANUAL".
  if mainModeK and not activeK {
    set bannerK to "VTOL MANUAL".
    if groundK { set manualVtolBtnK:text to "APAGAR/PARK". }
  }
  if not pairK { set noteK to "Cargar X2 PARK 0.5.2+". }
  if parkedK and groundK and not activeK { set bannerK to "PARK". }
  if prepK<>"IDLE" {
    set bannerK to prepK.
    if nowK>=endMsgK { set noteK to "VTOL "+prepK+" | AG2 MANUAL". }
    if prepK="M_OPEN" or prepK="M_IGN" or prepK="M_MAIN" { set noteK to "Gas a 0 hasta LISTO". }
  }
  if agManualK and actionK="" { set actionK to "AG2_MANUAL". }
  if slowUiK or actionK<>"" or prepK<>"IDLE" or auxFaultK {
  set mechLabelK:text to doorStateK+"/"+edgarStateK.
  if prepK<>"IDLE" { set mechLabelK:text to prepK. }
  if not pairK { set auxLabelK:text to "AUX: cargar X2 PARK 0.5.2+". }
  else if mainModeK and bothMainK { set auxLabelK:text to "VTOL: gas principal MANUAL". }
  else if prepK="M_MAIN" { set auxLabelK:text to "Transferencia: mantener gas 0". }
  else if not modesK { set auxLabelK:text to "Revisar KFCSAux / modo". }
  else if not fieldsK { set auxLabelK:text to "AUX oculto / revisar modo". }
  else if not auxOkK { set auxLabelK:text to "AUX: requiere Independent". }
  else {
    set auxLabelK:text to "AUX "+round(pushK*100,1)+"%  FAN "+round(fanReadK,1)+"%  EDG "+round(jetReadK,1)+"%".
  }
  }
  if settlingK { set bannerK to "CAPTURA HOVER". }
  if rescueK { set bannerK to "RECOVERY / FRENO". }
  if levelingK { set bannerK to "RECOVERY / NIVELAR". }
  if mainModeK and not activeK {
    local gateColorK is "#FF5959".
    if hoverGateK="READY" { set gateColorK to "#69EF94". }
    if hoverGateK="RECOVERY" { set gateColorK to "#FFD24D". }
    set titleK:text to "KFCS 0.8.18 | <color="+gateColorK+">HOVER "+hoverGateK+"</color>".
  } else { set titleK:text to "KFCS 0.8.18   |   K-35 X2". }
  if panStageK="ACCEL" { set bannerK to "ACCEL "+round(alongK,1)+" / "+accelTargetK+" m/s". }
  else if panStageK="ARM_ACCEL" { set bannerK to "ACCEL / DRY". }
  else if panStageK="COOL" { set bannerK to "PANTHER COOL". }
  else if panStageK<>"OFF" { set bannerK to profileK+" "+panStageK+" "+round(100*panGasK,1)+"%". }
  else if panOnK>0 { set bannerK to "PANTHER / MANUAL". }
  if cRunK { set bannerK to "CRUISE "+round(alongK,1)+" m/s". }
  if nowK<endMsgK and msgK<>"LANDED - BRAKES ON" {
    set lampStateK to "NOTICE".
    set bannerK to "AVISO".
  }
  if rollGuidedK { set headingGapK to mod(goalYawK-hdgK+540,360)-180. }
  if turningK and nowK>=endMsgK {
    set noteK to "Giro "+round(turnRateK,1)+" deg/s   Alabeo "+round(bankK,1)+" deg".
  }
  if panStageK="ACCEL" and slowingK {
    set bannerK to "ACCEL "+round(alongK,1)+" > "+accelTargetK+" m/s".
    if nowK>=endMsgK { set noteK to "Reduciendo velocidad en ACCEL". }
  }
  if not zeroRunK and (not returningK or panStageK="ACCEL") { set zDoneK to false. }
  if zDoneK and activeK and hoverK and not landK and alertK="" and faultK="" and not rescueK and not levelingK {
    set bannerK to zNameK+" COMPLETADO".
    set lampStateK to "NOTICE".
  }
  if panStageK="ACCEL" and abs(aslK-targetK)>2 {
    set lampStateK to "NOTICE".
    set bannerK to "ALTURA "+round(aslK-targetK,1)+" m".
  }
  if panStateK<>"OFF" and panStateK<>"ON" {
    set lampStateK to "PANTHER".
    set bannerK to "PANTHER "+panStateK.
  }
  if nowK<warpUntilK {
    set lampStateK to "WARP".
    set bannerK to "WARP CANCELADO".
  }
  if lowFuelK and (activeK or not groundK) {
    set lampStateK to "RESERVE".
    set bannerK to "RESERVA  "+round(fuelLfK,1)+" LF".
    if activeK and not landK and nowK>=endMsgK {
      set noteK to "LAND auto en ~"+round(max(0,(fuelLfK-triggerLfK)/planFlowK),0)+" s".
    }
  }
  if nowK<redUntilK or ((panStateK="SINGLE" or panStateK="ASYM") and lampStateK<>"RESERVE") {
    set lampStateK to "CAUTION".
    set bannerK to "REVISAR CONTROL".
    if panStateK="SINGLE" or panStateK="ASYM" { set bannerK to "PANTHER ASIMETRICO". }
  }
  if emergencyK {
    set lampStateK to "EMERGENCY".
    set bannerK to "EMERGENCIA LF".
    if landK { set bannerK to "LAND EMERGENCIA". }
  }
  if nowK<endMsgK and msgK="LANDED - BRAKES ON" and lampStateK="NORMAL" { set bannerK to "LANDED". }
  if lampStateK<>"NORMAL" { set colorK to "#FFD24D". }
  if lampStateK="CAUTION" or emergencyK { set colorK to "#FF5959". }
  local lightsK is "===".
  if (lampStateK="RESERVE" or lampStateK="CAUTION" or emergencyK) and mod(nowK,1)<0.5 {
    set lightsK to "!!!".
    set colorK to "#FFFFFF".
  }
  if foldFaultK<>"" and not activeK and not groundK {
    set bannerK to "MANUAL PANTHER". set colorK to "#FF5959".
  }
  if recAirK and not emergencyK {
    set bannerK to "RECOVER / VS "+round(vsK,1). set colorK to "#FFD24D".
    if autoRecK { set bannerK to "AUTO RECOVER / VS "+round(vsK,1). }
    else if nowK-resumeAtK<4 { set bannerK to "RECOVER / SOLTAR MANDOS". }
  }
  set lampK:text to "<color="+colorK+"><b>"+lightsK+" "+bannerK+" "+lightsK+"</b></color>".
  if not diagLoadedK { set diagLabelK:text to "PITCH: SIN DLL". }
  else if not axesOkK { set diagLabelK:text to "PITCH: espera HOVER". }
  else {
    local axisTxtK is "P "+round(100*kosAxisK,0)+"/"+round(100*kspAxisK,0)+"%".
    if satNowK { set axisTxtK to axisTxtK+" SAT "+round(satTimeK,1)+"s". }
    if cleanFastK and loopPeriodK>0 { set axisTxtK to axisTxtK+" "+round(1/loopPeriodK,1)+" Hz". }
    set diagLabelK:text to axisTxtK.
  }
  if rejoinK and nowK>=endMsgK and not lowFuelK and not emergencyK { set noteK to "RESUME progresivo / A"+accelTargetK. }
  if zDoneK and bannerK=(zNameK+" COMPLETADO") {
    set noteK to "Ensayo completado / volviendo a HOVER".
    if restoreLiftK { set noteK to "VTOL / estable "+round(levelTimeK,1)+"/3 s". }
  }
  set lastCruiseLabelK:text to "Ultimo CR: "+lastCruiseK:replace("CR_",""):replace("INC_RESTORE_TIMEOUT","TIEMPO").
  set speed100K:text to "100". set speed150K:text to "150".
  set speed200K:text to "200". set speed250K:text to "250".
  if cleanGoalK=100 { set speed100K:text to "[100]". }
  if cleanGoalK=150 { set speed150K:text to "[150]". }
  if cleanGoalK=200 { set speed200K:text to "[200]". }
  if cleanGoalK=250 { set speed250K:text to "[250]". }
  set cBtnK:text to "CRUISE "+cleanGoalK.
  set cInfoK:text to "Desde HOVER HOLD".
  if airCandidateK and not activeK {
    set cBtnK:text to "RECOVER". set cInfoK:text to "Capturar y nivelar".
    if airDenyK<>"" { set cInfoK:text to airDenyK. }
  }
  if cBrakeK and not airCandidateK { set cInfoK:text to "Freno / "+cReasonK. }
  if cRunK {
    set cBtnK:text to "HOVER".
    set cInfoK:text to "Acelerando a 100 m/s".
    if incReadyK { set cInfoK:text to "Transicion "+round(100*cmdK,1)+"% VTOL". }
    if seekK { set cInfoK:text to "Ajustando cabeceo". }
    if zeroLockK { set cInfoK:text to "VTOL 0% / "+floor(cTimeK)+" s". }
    if foldK="STOPPING" { set cInfoK:text to "Apagando VTOL". }
    if foldK="CLOSING" { set cInfoK:text to "Cerrando VTOL". }
    if foldK="CLEAN" {
      set cInfoK:text to "CLEAN / "+floor(cleanSecsK)+" s".
      if cleanSecsK<8 { set cInfoK:text to "CLEAN / estabilizando". }
      if cleanFastK { set cInfoK:text to "CLEAN "+round(cleanRefK,0)+" / "+cleanGoalK+" m/s". }
      if cleanFastK and cleanCreepK { set cInfoK:text to "ACEL SUAVE / "+round(cleanRefK,1)+" m/s". }
      if cleanFastK and cleanPausedK { set cInfoK:text to "CORR ALT / "+round(cleanRefK,1)+" m/s". }
      if cleanBackK<>"" { set cInfoK:text to "HOVER / bajando a 100". }
      if cleanBackK="CR_MARGIN" { set cInfoK:text to "MARGEN / regreso a 100". }
      if recAirK { set cInfoK:text to "Nivelando "+round(recStableK,1)+" / 2.5 s". }
      if autoRecK { set cInfoK:text to "Estabilizando / "+round(cleanRefK,1)+" m/s". }
      if autoRecK and (recReturnK or cleanBackK<>"") { set cInfoK:text to "HOVER al estabilizar". }
      if cleanFastK and excessVsSecsK>0 { set cInfoK:text to "RECUP VS / "+round(vsK,1)+" m/s". }
    }
    if unfoldK<>"" and foldK="CLOSING" { set cInfoK:text to "HOVER solicitado". }
    if foldK="OPENING" { set cInfoK:text to "Desplegando VTOL". }
    if foldK="IGNITING" { set cInfoK:text to "Encendiendo VTOL". }
    if restoreLiftK { set cInfoK:text to "Recuperando VTOL". }
    if nowK>=endMsgK and lampStateK="NORMAL" and not lowFuelK and not emergencyK {
      set noteK to "HOVER para volver".
      if cleanFastK and panGasK>0.995 { set noteK to "Panther DRY al 100%". }
      if cleanBackK<>"" and cleanFastK { set noteK to "Regreso a 100 / estable "+round(cleanWaitK,1)+" s". }
      if cleanBackK="CR_MARGIN" and cleanFastK and hK+6*min(0,vsK)>=110 and abs(vsK)<=1.5 and abs(bankK)<3 {
        set noteK to "Elegir velocidad para retomar CRUISE".
      }
      if restoreLiftK { set noteK to cReasonK+" / estable "+round(levelTimeK,1)+"/3 s". }
    }
  }
  set hintK:text to noteK.
  set accelBtnK:text to "ACCEL "+accelTargetK+" m/s".
  if returningK { set accelBtnK:text to "RESUME A"+accelTargetK. }
  if returningK and panStageK="COOL" { set accelBtnK:text to "COOL / RESUME". }
  if panStageK="ACCEL" or panStageK="ARM_ACCEL" { set accelBtnK:text to "HOVER". }
  if slowUiK or actionK<>"" {
  set panLabelK:text to panOnK+"/"+panCountK+" "+round(thrustPanAK,1)+"/"+round(thrustPanBK,1)+" kN "+panResultK.
  if panOnK=0 and panStageK="OFF" {
    set panLabelK:text to panStateK+" "+panAMK+"/"+panBMK+" "+panResultK.
  }
  }
  local panKeyK is panStateK+panAMK+panBMK+panOnK.
  if actionK="" and panKeyK<>lastPanK { set actionK to "PAN_"+panStateK. }
  set lastPanK to panKeyK.
  if actionK="" and lampStateK<>previousLampK { set actionK to "LIGHT_"+lampStateK. }
  set previousLampK to lampStateK.
  if nowK>=nextK or activeK or mainModeK or phaseK<>oldModeK or actionK<>"" or pressedK or sasPressK or blockedK {
    set nextK to nowK+0.2.
    set oldModeK to phaseK.
    if homeconnection:isconnected {
      if fileK = "" {
        local baseK is "0:/kfcs0818_"+round(startK,0)+"_".
        until fileK <> "" {
          set seqK to seqK+1.
          local testK is baseK+seqK+".csv".
          if not exists(testK) { set fileK to testK. }
        }
        log "s;mode;asl_m;radar_m;target_asl;vs_ms;hs_ms;forward_ms;right_ms;pitch_deg;bank_deg;gas_pct;fan_kN;edgar_kN;pilot_pitch;pilot_roll;pilot_yaw;sas;mass_t;status;fault;horizontal;event;vs_target;heading;target_heading;target_pitch;target_bank;anchor_m;speed_limit;alert;to_stage;prelaunch_air;hover_btn;sas_btn;twr_v_est;twr90_est;pitch_rate;peak_delta_pitch;abort_reason;fan_air;fan_cap;intake_air;intake_cap;fan_jet_ratio;edgar_pct_model;twr100_est;fan_scale;jet_scale;flat_s;fan_limit_pct;edgar_limit_pct;liquid_fuel;vs_selected;radar_brake;h_limit_ms;h_ref_ms;hdg_selected;gear_group;brakes_group;vertical_reserve_ms2;brake_accel_ms2;recovery;gas_ceiling_pct;boost_active;warp_index;warp_cancel;warp_count;lf_s;lf_avg_s;endurance_s;land_lf;trigger_lf;low_lf;emergency_land;lamp;pan_count;pan_ignited;pan_state;pan_a_mode;pan_b_mode;pan_a_limit;pan_b_limit;pan_a_kN;pan_b_kN;ag2;edgar_deploy;fan_doors;prep;aux_cmd_pct;main_pct;aux_owned;fan_aux_pct;edgar_aux_pct;aux_available;aux_mismatch;pan_stage;pan_cmd_pct;pan_result;pan_peak_min_kN;pan_stage_s;ground;contact_s;fan_ign;edgar_ign;vtol_off;parked;pan_profile;pan_target_pct;pan_duration_s;pan_pair_cap_kN;along_ms;cross_ms;accel_braking;accel_target_ms;stop_est_m;stop_est_s;vtol_weight_pct;hard_limit_ms;drag_bias_pct;vert_acc_ms2;aero_valid;aero_pct;lift_feed_pct;alt_err_m;climb_set_ms;accel_slowing;accel_cut_ms;turn_active;turn_ref_dps;turn_radius_est_m;heading_error_deg;stop_mass_blend;trip_m;aoa_valid;aoa_deg;aero_vertical_kN;pan_vertical_kN;wheel_n;wheel_l;wheel_r;wheel_count;manual_main;roll_guided;airbrake_auto;resume_press;mode_readable;fan_ind;edgar_ind;aux_visible;direct_hover_request;lever_transfer;vs_arrest;min_capture_radar_m;manual_brake_release;max_capture_radar_m;hover_gate;pr_rate_dps;recovery_hover;leveling;hover_denial;steady_s;steady_aero_pct;auto_run;pan_ceiling_pct;inc_stage;inc_cmd_deg;inc_ready;inc_sample_ok;stop_calibrated;cycle_s;spool_dt_s;ui_refresh;window_ok_pct;window_abs_vs;window_pass;vs_gain;net_acc_ms2;lead_delta_ms;resume_blend;inc_first;wing_test;vtol_idle_ok;vtol_near_zero;near_zero_s;restore_vtol;lift_recovery;pitch_kos;pitch_ksp;pitch_valid;pitch_error_deg;pitch_sat;pitch_sat_s;z_run;z_seek;z_good;z_s;z_best_s;z_trim_deg;z_exit;lock_prev;lock_cmd;lock_elapsed_s;transfer_pct;restore_stable_s;z_slope;z_bleed;z_rise_sample;z_fine;z_pitch_hold;z_fine_active;z_assist;z_delta_pct;restore_limit_s;cruise_state;cruise_s;cruise_reason;cruise_settle_s;cr_lift_bias_pct;cr_risk;cr_last;air_vtol;clean_s;open_request;air_fault;door_margin;open_pan_pct;pan_floor_pct;vs_guard_ms;clean_goal;clean_ref;clean_return;clean_wait;clean_bias;wing_vs_ref_ms;wing_vs_forecast_ms;osc_period_s;osc_alt_pp_m;osc_peak_vs_ms;pitch_ts_cmd_s" to fileK.
      }
      local lineK is ""+round(nowK-startK,3)+";"+phaseK+";"+round(aslK,2)+";"+round(hK,2)+";"+round(targetK,2).
      set lineK to lineK+";"+round(vsK,3)+";"+round(hsK,3)+";"+round(vdot(velK,attK:forevector),3)+";"+round(vdot(velK,attK:starvector),3).
      set lineK to lineK+";"+round(fpK,2)+";"+round(bankK,2)+";"+round(100*cmdK,2)+";"+round(fanK,2)+";"+round(jetK,2).
      set lineK to lineK+";"+round(ship:control:pilotpitch,3)+";"+round(ship:control:pilotroll,3)+";"+round(ship:control:pilotyaw,3).
      local distanceK is vxcl(vertK,anchorK:position):mag.
      set lineK to lineK+";"+sas+";"+round(ship:mass,3)+";"+flightStatusK+";"+faultK+";"+horizK+";"+actionK+";"+round(demandK,3).
      local faK is -1.
      local fcK is -1.
      local iaK is -1.
      local icK is -1.
      for resK in resourcesK {
        if resK:name="FanIntakeAir" {
          set faK to round(resK:amount,5).
          set fcK to resK:capacity.
        }
        if resK:name="IntakeAir" {
          set iaK to round(resK:amount,5).
          set icK to resK:capacity.
        }
      }
      set lineK to lineK+";"+round(hdgK,2)+";"+round(yawK,2)+";"+round(wantedPK,2)+";"+round(wantedBK,2)+";"+round(distanceK,2)+";"+speedK+";"+alertK+";"+toStageK+";"+airborneK+";"+pressedK+";"+sasPressK+";"+round(twK,3)+";"+round(estK,3)+";"+round(dpK,2)+";"+round(peakPitchK,2)+";"+reasonK.
      set lineK to lineK+";"+faK+";"+fcK+";"+iaK+";"+icK+";"+round(ratioK,4)+";"+round(suggestK,2).
      log lineK+";"+round(fullK,3)+";"+round(fanScaleK,4)+";"+round(jetScaleK,4)+";"+round(flatK,2)+";"+fanPctK+";"+jetPctK+";"+round(fuelLfK,2)+";"+rateK+";"+boundVsK+";"+hMaxK+";"+round(hRefK:mag,3)+";"+round(goalYawK,2)+";"+gear+";"+brakes+";"+round(spareK,3)+";"+round(decelK,3)+";"+recoverK+";"+round(100*gasCeilK,0)+";"+(recoverK and cmdK>0.90)+";"+warpIndexK+";"+blockedK+";"+warpCountK+";"+round(flowK,4)+";"+round(burnK,4)+";"+enduranceK+";"+round(landLfK,2)+";"+round(triggerLfK,2)+";"+lowFuelK+";"+emergencyK+";"+lampStateK+";"+panCountK+";"+panOnK+";"+panStateK+";"+panAMK+";"+panBMK+";"+panALK+";"+panBLK+";"+round(thrustPanAK,2)+";"+round(thrustPanBK,2)+";"+ag2+";"+edgarStateK+";"+doorStateK+";"+prepK+";"+round(pushK*100,2)+";"+round(pilotK*100,2)+";"+auxOwnedK+";"+round(fanReadK,2)+";"+round(jetReadK,2)+";"+auxOkK+";"+auxFaultK+";"+panStageK+";"+round(100*panGasK,2)+";"+panResultK+";"+round(panPeakK,3)+";"+round(nowK-pulseStartK,2)+";"+groundK+";"+round(touchK,2)+";"+fanOnK+";"+jetOnK+";"+vtolOffK+";"+parkedK+";"+runLabelK+";"+pulsePctK+";"+pulseSecondsK+";"+pairCapK+";"+round(alongK,3)+";"+round(crossSpeedK,3)+";"+returningK+";"+accelTargetK+";"+round(stopMetersK,2)+";"+round(stopSecsK,2)+";"+round(vtolShareK,2)+";"+hardSpeedK+";"+round(100*dragBiasK,3)+";"+round(verticalAccK,3)+";"+aeroValidK+";"+round(aeroPctK,2)+";"+round(liftFeedK*100,3)+";"+round(aslK-targetK,2)+";"+speedK+";"+slowingK+";"+(speedGuardK+3)+";"+turningK+";"+round(turnRateK,3)+";"+round(turnRadiusK,1)+";"+round(headingGapK,2)+";"+round(massScaleK,3)+";"+round(tripMetersK,2)+";"+aoaValidK+";"+round(aoaDegK,3)+";"+round(aeroForceK,3)+";"+round(panVerticalK,3)+";"+noseWheelK+";"+leftWheelK+";"+rightWheelK+";"+wheelHitsK+";"+mainModeK+";"+rollGuidedK+";"+brakeOwnedK+";"+resumeK+";"+modesK+";"+fanIndK+";"+jetIndK+";"+fieldsK+";"+directK+";"+tookGasK+";"+settlingK+";"+round(minCaptureK,2)+";"+releasedBrakeK+";"+round(maxCaptureK,2)+";"+hoverGateK+";"+round(slewAttK,2)+";"+rescueK+";"+levelingK+";"+denyK+";"+round(sampleRunK,2)+";"+round(aeroSumK/max(0.001,sampleRunK),2)+";"+sweepK+";"+round(jetCeilK*100,1)+";"+incStepK+";"+round(incCmdK,3)+";"+incReadyK+";"+incValidK+";"+calibratedK+";"+round(sampleDtK,4)+";"+round(spoolDtK,4)+";"+slowUiK+";"+round(100*winGoodK/max(0.001,sampleRunK),2)+";"+round(winAbsK/max(0.001,sampleRunK),3)+";"+winPassK+";"+vsGainK+";"+round(netAccK,4)+";"+round(leadDeltaK,4)+";"+rejoinK+";"+firstIncK+";"+wingRunK+";"+graceK+";"+wingOnlyK+";"+round(wingTimeK,2)+";"+restoreLiftK+";"+takeLiftK+";"+round(kosAxisK,4)+";"+round(kspAxisK,4)+";"+axesOkK+";"+round(noseErrK,3)+";"+satNowK+";"+round(satTimeK,2)+";"+zeroRunK+";"+seekK+";"+zeroGoodK+";"+round(streakK,2)+";"+round(bestZeroK,2)+";"+round(trimRefK,3)+";"+liftReasonK+";"+lockWasK+";"+zeroLockK+";"+round(max(0,nowK-lockSinceK)*lockFlagK,2)+";"+round(100*transferGasK,2)+";"+round(levelTimeK,2)+";"+round(zSlopeK,5)+";"+zBleedK+";"+zRiseNowK+";"+fineStepK+";"+zPitchHoldK+";"+zFineK+";"+round(zAssistK,4)+";"+round(100*zDeltaK,4)+";"+round(restoreLimitK,2)+";"+cStateK+";"+round(cTimeK,2)+";"+cReasonK+";"+round(cStableK,2)+";"+round(100*cLiftBiasK,3)+";"+(cRunK and cRiskK)+";"+lastCruiseK+";"+foldK+";"+round(cleanSecsK,2)+";"+unfoldK+";"+foldFaultK+";"+doorMarginK+";"+round(openDragK*100,2)+";"+round(panFloorK*100,2)+";"+cVsMaxK+";"+cleanGoalK+";"+round(cleanRefK,2)+";"+cleanBackK+";"+round(cleanWaitK,2)+";"+round(cleanBiasK,4)+";"+round(wingVsRefK,3)+";"+round(wingVsNextK,3)+";"+round(oscPeriodK,2)+";"+round(oscSpanK,2)+";"+round(oscVsK,3)+";"+round(sentTsK,4) to fileK.
      set recK:text to "REC "+fileK.
    } else { set recK:text to "CSV pausa sin enlace". }
    local timeTxtK is "--:--".
    if enduranceK>=0 {
      local secK is mod(enduranceK,60).
      local padK is "".
      if secK<10 { set padK to "0". }
      set timeTxtK to ""+floor(enduranceK/60)+":"+padK+secK.
    }
    set fuelLabelK:text to ""+round(flowK,3)+" LF/s  "+timeTxtK+"  LAND ~"+round(landLfK,1)+" LF".
    if foldK="CLEAN" {
      set fuelLabelK:text to round(flowK,3)+" LF/s   Autonomia ~"+timeTxtK.
    }
    local gearTxtK is "UP".
    local brakeTxtK is "OFF".
    if gear { set gearTxtK to "DOWN". }
    if brakes { set brakeTxtK to "ON". }
    local brakeOwnerK is brakeTxtK.
    if brakeOwnedK { set brakeOwnerK to "AUTO". }
    set gearLabelK:text to gearTxtK+" "+wheelTextK+" B "+brakeOwnerK+" LF "+round(fuelLfK,1).
  }
  // Only modify the steering pitch time constant during high-speed CLEAN.
  // Never compete with SteeringManager through raw FlightCtrlState writes.
  if cleanFastK and activeK and foldK="CLEAN" and not doneK and hsK>150 {
    if not tuneTsK and not tsOverrideK {
      set baseTsK to steeringmanager:pitchts.
      set sentTsK to baseTsK. set tuneTsK to true.
    }
    if tuneTsK {
      if abs(steeringmanager:pitchts-sentTsK)>0.001 {
        set tuneTsK to false. set tsOverrideK to true.
      } else {
        local tsGoalK is baseTsK-min(0.35,max(0,baseTsK-1.65))*min(1,(hsK-150)/75).
        local tsMoveK is limK(tsGoalK-sentTsK,0.06*gasDtK).
        if abs(tsMoveK)>0.0001 {
          set sentTsK to sentTsK+tsMoveK.
          set steeringmanager:pitchts to sentTsK.
        }
      }
    }
  } else {
    if tuneTsK and abs(steeringmanager:pitchts-sentTsK)<=0.001 {
      set steeringmanager:pitchts to baseTsK.
    }
    set tuneTsK to false. set sentTsK to 0.
    if not cleanFastK { set tsOverrideK to false. }
  }
  // CONFIG:IPU is shared. Respect a higher setting or a user override.
  if cleanFastK and activeK and foldK="CLEAN" and not doneK {
    if not boostIpuK {
      set priorIpuK to config:ipu.
      if priorIpuK<800 { set config:ipu to 800. }
      set boostIpuK to true.
    }
  } else if boostIpuK {
    if priorIpuK<800 and config:ipu=800 { set config:ipu to priorIpuK. }
    set boostIpuK to false.
  }
  wait 0.02.
}
panelK:hide().
