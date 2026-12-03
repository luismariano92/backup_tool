# BMW i3 50 xDrive longitudinal model

Open `BMWi3Longitudinal/package.mo` in Dymola (or load the package directory), then simulate
`BMWi3Longitudinal.Example`. The example applies a 0.6 accelerator command after 1 s, a 0.5
brake command after 35 s, and a constant 0.03 rad uphill grade for 60 s. Modelica Standard
Library signal sources are used; there are no external package dependencies.

`LongitudinalVehicle` integrates position and nonnegative forward speed. Inputs `accelerator`
and `brake` are normalized commands clamped to 0..1; `grade` is an angle in radians, positive
uphill. Outputs include position, speed, acceleration, equivalent drive/brake forces, and total
road load. The initial state is at zero position and rest. Set `useThirtyMinutePower=true` to
use the 30-minute power rating in place of peak power.

The translational model uses an MSL `Mass` driven by an MSL `Sources.Force`. The force source
and the absolute position, speed, and acceleration sensors share `mass.flange_a`; `mass.flange_b`
is left unconnected, so it has zero external force flow; it is not itself a ground connection.
The force source uses its default `useSupport=false`, which internally references translational
ground. A positive force-source input applies force in the positive flange direction and therefore
produces positive acceleration. The source input is the existing net force, except that negative
net force is clamped to zero when speed is already zero or lower. This keeps the vehicle forward-only
while allowing it to stop at a positive position: it is an acceleration/force clamp, not an
absolute-position hard stop.

## Specifications and assumptions

BMW publishes 345 kW peak system power and 645 Nm system torque for the i3 50 xDrive. The
German technical table lists 170 kW 30-minute power and 2,280 kg weight. The model uses the
power ratings but **does not use 645 Nm**: BMW does not specify the torque measurement point or
front/rear distribution, so it must not be interpreted here as wheel or axle torque. BMW's
listed weight convention is also unclear; 2,280 kg is used only as a lumped mass input, not as a
verified simulation mass.

BMW says the vehicle has one motor per axle, but this model does not resolve axle torque split,
motor behavior, tire forces, or rotational wheel dynamics. The following default values are
explicit, editable assumptions and are not BMW-published specifications: 12 kN equivalent
drive-force cap, 15 kN braking-force cap, 0.5 m/s power-limit speed floor, 0.90 drivetrain
efficiency, 0.012 rolling-resistance coefficient, 0.70 m² CdA, and 1.225 kg/m³ air density.
CdA and tire fitment are not available in the cited BMW information; no effective tire radius is
assumed. The default CdA and other assumed parameters require user replacement or calibration
for a particular study.

This is a compact equivalent-force model, not a validated performance prediction. It omits
axle torque distribution, in-wheel rotational dynamics, tire slip/traction limits, detailed
powertrain controls, regenerative braking, and thermal behavior. A selected power rating is
converted to an equivalent wheel-force ceiling using the assumed efficiency; the separate
force cap regularizes low-speed behavior.

## Sources

- [BMW: The new BMW i3, second model of the Neue Klasse](https://newsroom.bmwgroup.com/global/the-new-bmw-i3-second-model-of-the-neue-klasse/) — 50 xDrive system power and torque; one motor per axle.
- [BMW Germany: BMW i3 Limousine technical data](https://www.bmw.de/de/neufahrzeuge/3er/limousine/bmw-i3-limousine-technische-daten.html) — listed 30-minute power and weight. Weight convention is not stated clearly.
- [BMW: The new BMW 3 Series](https://newsroom.bmwgroup.com/global/the-new-bmw-3-series/) — model/variant context.
- [BMW: First BMW i3 handed over to customers](https://newsroom.bmwgroup.com/global/sheer-driving-pleasure-future-from-munich-first-bmw-i3-handed-over-to-customers/) — customer handovers reported November 30, 2026.

Published figures above are the BMW-reported i3 50 xDrive data, not the separate 40 xDrive
variant. Gravity uses the Modelica Standard Library constant `Modelica.Constants.g_n`
([MSL 4.1.0 source](https://github.com/modelica/ModelicaStandardLibrary/blob/v4.1.0/Modelica/Constants.mo)).
No BMW-specific aerodynamic or tire data is inferred.
