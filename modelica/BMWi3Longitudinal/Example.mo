within BMWi3Longitudinal;
model Example
  Modelica.Blocks.Sources.Step accelerator(
    height=0.6,
    startTime=1)
    annotation(Placement(transformation(origin={-120,80},
      extent={{-20,-20},{20,20}})));
  Modelica.Blocks.Sources.Step brake(
    height=0.5,
    startTime=35)
    annotation(Placement(transformation(origin={-120,0},
      extent={{-20,-20},{20,20}})));
  Modelica.Blocks.Sources.Constant roadGrade(k=0.03)
    annotation(Placement(transformation(origin={-120,-80},
      extent={{-20,-20},{20,20}})));
  LongitudinalVehicle vehicle
    annotation(Placement(transformation(extent={{50,-50},{150,50}})));
equation
  connect(accelerator.y, vehicle.accelerator)
    annotation(Line(points={{-100,80},{-20,80},{-20,35},{55,35}},
      color={0,0,127}));
  connect(brake.y, vehicle.brake)
    annotation(Line(points={{-100,0},{0,0},{0,22.5},{55,22.5}},
      color={0,0,127}));
  connect(roadGrade.y, vehicle.grade)
    annotation(Line(points={{-100,-80},{25,-80},{25,10},{55,10}},
      color={0,0,127}));
  annotation(experiment(
    StartTime=0,
    StopTime=60,
    Tolerance=1e-6,
    Interval=0.1),
    Diagram(coordinateSystem(extent={{-180,-120},{180,120}})));
end Example;
