# BMW i8 vehicle dynamics (MATLAB / GNU Octave)

How fast can a BMW i8 accelerate, and what holds it back? This model calculates the forces on the car in all six gears and runs it from 0 to 100 km/h.

I made the first version alone for a mechanical engineering course in August 2025. It covered air drag, rolling resistance, hills, and the force and acceleration in each gear. In 2026 I came back to it, replaced the car data with BMW's published figures and added the tyre grip limit, the 0 to 100 km/h run and a check of my assumptions.

![Tractive force graph](figures/tractive_force.png)

## Results

| | Model | BMW |
|---|---|---|
| 0 to 100 km/h | 4.6 s | 4.4 s |
| Gear changes | 46 and 84 km/h | |
| Highest acceleration | 9.7 m/s² | |
| Steepest hill in 1st gear | 99.5% | |

The 4.6 s includes two gear changes of 0.2 s each. With instant gear changes the same run takes 4.2 s, so BMW's 4.4 s lies between my two cases.

What holds the car back:

- **Climbing in 1st gear: the tyres.** The gearing could give 25.9 kN at the wheels, but the tyres can only pass on about 15.1 kN.
- **Accelerating in 1st gear: the rotating parts.** About 40% of the torque goes into spinning up the drivetrain. The tyres reach their limit only at around 28 to 30 km/h.
- **High speed: the air.** At 250 km/h, air drag alone takes about 111 kW of the 275 kW system power.

## Can you trust the 4.6 s?

Only as a rough check. It is close to BMW's time, but some of my simplifications make the car faster and others make it slower, and they partly cancel out. To see which ones matter, I changed one input at a time:

| Input | Changed from | To | Effect on the time |
|-------|--------------|----|--------------------|
| Gear term of the rotating mass factor | 0.0025 | 0.0015 / 0.0035 | −0.32 s / +0.40 s |
| Time per gear change | 0.2 s | 0.1 s / 0.3 s | −0.20 s / +0.20 s |
| Vehicle mass, with driver (EU) | 1,535 kg | 1,610 kg | +0.21 s |
| Drivetrain efficiency | 0.92 | 0.88 / 0.95 | +0.19 s / −0.13 s |
| Dynamic rolling radius | 0.333 m | 0.325 m / 0.341 m | −0.06 s / +0.07 s |
| Tyre-road friction coefficient | 1.0 | 0.9 / 1.1 | +0.05 s / no change |
| Rolling resistance curve | × 1 | × 1.5 | +0.02 s |

The rotating mass matters most, and it is also one of the inputs I know least about. That is the first number I would replace with real data. Rolling resistance hardly matters here.

The biggest simplification is the drivetrain. In the real car the engine drives the rear wheels and the electric motor drives the front wheels through its own gearbox. My model sends all the torque through one six-speed gearbox.

## Run it

Install [GNU Octave](https://octave.org/) or use MATLAB. From the repository folder:

```octave
run('scripts/bmw_i8_analysis.m')   % results and six figures
run('scripts/sensitivity.m')       % the table above
```

## More

- [The model in detail](docs/model.md): all input data with sources, equations, limits, figures and changes
- [`scripts/VehicleData.m`](scripts/VehicleData.m): the inputs, each marked as BMW data, estimate or assumption

[MIT license](LICENSE).
