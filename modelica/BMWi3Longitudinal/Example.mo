within BMWi3Longitudinal;
model Example
  Modelica.Blocks.Sources.Step accelerator(
    height=0.6,
    startTime=1);
  Modelica.Blocks.Sources.Step brake(
    height=0.5,
    startTime=35);
  Modelica.Blocks.Sources.Constant roadGrade(k=0.03);
  LongitudinalVehicle vehicle;
equation
  connect(accelerator.y, vehicle.accelerator);
  connect(brake.y, vehicle.brake);
  connect(roadGrade.y, vehicle.grade);
  annotation(experiment(
    StartTime=0,
    StopTime=60,
    Tolerance=1e-6,
    Interval=0.1));
end Example;
