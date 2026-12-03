within BMWi3Longitudinal;
model LongitudinalVehicle
  Modelica.Blocks.Interfaces.RealInput accelerator(unit="1")
    "Driver accelerator command, clamped to 0..1"
    annotation(Placement(transformation(extent={{-100,60},{-80,80}}),
      iconTransformation(extent={{-100,60},{-80,80}})));
  Modelica.Blocks.Interfaces.RealInput brake(unit="1")
    "Driver brake command, clamped to 0..1"
    annotation(Placement(transformation(extent={{-100,35},{-80,55}}),
      iconTransformation(extent={{-100,35},{-80,55}})));
  Modelica.Blocks.Interfaces.RealInput grade(unit="rad")
    "Road grade angle, positive uphill"
    annotation(Placement(transformation(extent={{-100,10},{-80,30}}),
      iconTransformation(extent={{-100,10},{-80,30}})));

  Modelica.Blocks.Interfaces.RealOutput position(unit="m")
    annotation(Placement(transformation(extent={{80,65},{100,85}}),
      iconTransformation(extent={{80,65},{100,85}})));
  Modelica.Blocks.Interfaces.RealOutput speed(unit="m/s")
    annotation(Placement(transformation(extent={{80,43},{100,63}}),
      iconTransformation(extent={{80,43},{100,63}})));
  Modelica.Blocks.Interfaces.RealOutput acceleration(unit="m/s2")
    annotation(Placement(transformation(extent={{80,21},{100,41}}),
      iconTransformation(extent={{80,21},{100,41}})));
  Modelica.Blocks.Interfaces.RealOutput driveForce(unit="N")
    annotation(Placement(transformation(extent={{80,-1},{100,19}}),
      iconTransformation(extent={{80,-1},{100,19}})));
  Modelica.Blocks.Interfaces.RealOutput brakeForce(unit="N")
    annotation(Placement(transformation(extent={{80,-23},{100,-3}}),
      iconTransformation(extent={{80,-23},{100,-3}})));
  Modelica.Blocks.Interfaces.RealOutput roadLoad(unit="N")
    "Sum of rolling, aerodynamic, and grade loads"
    annotation(Placement(transformation(extent={{80,-45},{100,-25}}),
      iconTransformation(extent={{80,-45},{100,-25}})));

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
    v(start=0, fixed=true))
    annotation(Placement(transformation(origin={120,0},
      extent={{-10,-10},{10,10}})));
  Modelica.Mechanics.Translational.Sources.Force forceSource
    annotation(Placement(transformation(origin={-120,0},
      extent={{-10,-10},{10,10}})));
  Modelica.Mechanics.Translational.Sensors.PositionSensor positionSensor
    annotation(Placement(transformation(origin={-30,110},
      extent={{-10,-10},{10,10}})));
  Modelica.Mechanics.Translational.Sensors.SpeedSensor speedSensor
    annotation(Placement(transformation(origin={-30,55},
      extent={{-10,-10},{10,10}})));
  Modelica.Mechanics.Translational.Sensors.AccSensor accelerationSensor
    annotation(Placement(transformation(origin={-30,-55},
      extent={{-10,-10},{10,10}})));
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
  connect(forceSource.flange, mass.flange_a)
    annotation(Line(points={{-110,0},{110,0}}, color={0,127,0}));
  connect(positionSensor.flange, mass.flange_a)
    annotation(Line(points={{-40,110},{-55,110},{-55,130},{45,130},
      {45,0},{110,0}},
      color={0,127,0}));
  connect(speedSensor.flange, mass.flange_a)
    annotation(Line(points={{-40,55},{-55,55},{-55,75},{70,75},{70,0},
      {110,0}},
      color={0,127,0}));
  connect(accelerationSensor.flange, mass.flange_a)
    annotation(Line(points={{-40,-55},{-55,-55},{-55,-75},{85,-75},
      {85,0},{110,0}},
      color={0,127,0}));
  positionState = positionSensor.s;
  speedState = speedSensor.v;
  position = positionSensor.s;
  speed = speedSensor.v;
  acceleration = accelerationSensor.a;
  annotation(
    Icon(coordinateSystem(extent={{-100,-100},{100,100}}),
      graphics={
        Rectangle(
          extent={{-72,-30},{72,18}},
          radius=8,
          lineColor={45,55,65},
          fillColor={75,115,145},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{-47,18},{-29,44},{31,44},{53,18},{-47,18}},
          lineColor={45,55,65},
          fillColor={75,115,145},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{-38,23},{-25,39},{-4,39},{-4,23},{-38,23}},
          lineColor={45,55,65},
          fillColor={210,230,238},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{1,23},{1,39},{28,39},{42,23},{1,23}},
          lineColor={45,55,65},
          fillColor={210,230,238},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{-54,-45},{-24,-15}},
          lineColor={35,40,45},
          fillColor={45,50,55},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{29,-45},{59,-15}},
          lineColor={35,40,45},
          fillColor={45,50,55},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{-45,-36},{-33,-24}},
          lineColor={195,205,210},
          fillColor={195,205,210},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{38,-36},{50,-24}},
          lineColor={195,205,210},
          fillColor={195,205,210},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-17,-4},{20,12}},
          textString="EV",
          textColor={255,255,255},
          fontSize=12)}),
    Diagram(coordinateSystem(extent={{-200,-150},{200,150}})));
end LongitudinalVehicle;
