within BMWi3Longitudinal;
model LongitudinalVehicle
  Modelica.Blocks.Interfaces.RealInput accelerator(unit="1")
    "Driver accelerator command, clamped to 0..1";
  Modelica.Blocks.Interfaces.RealInput brake(unit="1")
    "Driver brake command, clamped to 0..1";
  Modelica.Blocks.Interfaces.RealInput grade(unit="rad")
    "Road grade angle, positive uphill";

  Modelica.Blocks.Interfaces.RealOutput position(unit="m");
  Modelica.Blocks.Interfaces.RealOutput speed(unit="m/s");
  Modelica.Blocks.Interfaces.RealOutput acceleration(unit="m/s2");
  Modelica.Blocks.Interfaces.RealOutput driveForce(unit="N");
  Modelica.Blocks.Interfaces.RealOutput brakeForce(unit="N");
  Modelica.Blocks.Interfaces.RealOutput roadLoad(unit="N")
    "Sum of rolling, aerodynamic, and grade loads";

  parameter Modelica.Units.SI.Mass vehicleMass=2280
    "Lumped simulated mass; listed BMW weight convention is unclear";
  parameter Modelica.Units.SI.Power peakPower=345000
    "Published system peak power";
  parameter Modelica.Units.SI.Power thirtyMinutePower=170000
    "Published system 30-minute power";
  parameter Boolean useThirtyMinutePower=false
    "Select the published 30-minute rating instead of peak power";
  parameter Modelica.Units.SI.Force wheelForceLimit=12000
    "Unpublished equivalent drive-force cap assumption";
  parameter Modelica.Units.SI.Force maximumBrakeForce=15000
    "Unpublished equivalent braking-force cap assumption";
  parameter Modelica.Units.SI.Velocity powerLimitSpeed=0.5
    "Unpublished low-speed denominator floor for the power limit";
  parameter Real drivetrainEfficiency(min=0, max=1)=0.90
    "Unpublished lumped system-to-wheel efficiency assumption";
  parameter Real rollingResistanceCoefficient(min=0)=0.012
    "Unpublished rolling-resistance coefficient assumption";
  parameter Modelica.Units.SI.Area dragArea=0.70
    "Unpublished CdA assumption; not a BMW vehicle specification";
  parameter Modelica.Units.SI.Density airDensity=1.225
    "Unpublished nominal air-density assumption";
  parameter Modelica.Units.SI.Acceleration gravity=Modelica.Constants.g_n;

  Modelica.Units.SI.Position positionState(start=0, fixed=true);
  Modelica.Units.SI.Velocity speedState(start=0, fixed=true);
protected
  Modelica.Mechanics.Translational.Components.Mass mass(
    m=max(vehicleMass, Modelica.Constants.small),
    s(start=0, fixed=true),
    v(start=0, fixed=true));
  Modelica.Mechanics.Translational.Sources.Force forceSource;
  Modelica.Mechanics.Translational.Sensors.PositionSensor positionSensor;
  Modelica.Mechanics.Translational.Sensors.SpeedSensor speedSensor;
  Modelica.Mechanics.Translational.Sensors.AccSensor accelerationSensor;
  Real acceleratorCommand;
  Real brakeCommand;
  Modelica.Units.SI.Power availableWheelPower;
  Modelica.Units.SI.Force rollingForce;
  Modelica.Units.SI.Force aerodynamicForce;
  Modelica.Units.SI.Force gradeForce;
  Modelica.Units.SI.Force netForce;
  Modelica.Units.SI.Force effectiveForce;
equation
  acceleratorCommand = min(1, max(0, accelerator));
  brakeCommand = min(1, max(0, brake));
  availableWheelPower = drivetrainEfficiency *
    (if useThirtyMinutePower then thirtyMinutePower else peakPower);

  driveForce = acceleratorCommand *
    min(wheelForceLimit, availableWheelPower /
      max(speedState, max(powerLimitSpeed, Modelica.Constants.small)));
  brakeForce = brakeCommand * maximumBrakeForce;
  rollingForce = if speedState > 0 then
    rollingResistanceCoefficient * vehicleMass * gravity * cos(grade) else 0;
  aerodynamicForce = 0.5 * airDensity * dragArea *
    speedState * abs(speedState);
  gradeForce = vehicleMass * gravity * sin(grade);
  roadLoad = rollingForce + aerodynamicForce + gradeForce;
  netForce = driveForce - brakeForce - roadLoad;
  effectiveForce = if speed <= 0 and netForce < 0 then 0 else netForce;

  forceSource.f = effectiveForce;
  connect(forceSource.flange, mass.flange_a);
  connect(positionSensor.flange, mass.flange_a);
  connect(speedSensor.flange, mass.flange_a);
  connect(accelerationSensor.flange, mass.flange_a);
  positionState = positionSensor.s;
  speedState = speedSensor.v;
  position = positionSensor.s;
  speed = speedSensor.v;
  acceleration = accelerationSensor.a;
end LongitudinalVehicle;
