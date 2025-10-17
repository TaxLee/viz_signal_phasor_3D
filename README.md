# 3D Phasor Visualization Tool

An interactive MATLAB visualization tool for understanding complex phasors in 3D space.

## Description

This tool provides an interactive demonstration of phasor representation: `A * exp(-i*ω*t)`, visualized in three dimensions with real-time animation.

### Features

- **3D Trajectory Visualization**: Shows the complete path of the phasor in (t, Re, Im) space
- **Multiple Projections**: 
  - Time vs Real part
  - Time vs Imaginary part  
  - Complex plane (Re vs Im)
- **Interactive Controls**:
  - Adjustable real and imaginary components of amplitude
  - Variable frequency control
  - Animation playback with speed control
- **LaTeX Rendering**: Professional mathematical notation in plot labels

## Usage

Simply run the main function in MATLAB:

```matlab
visualize_phasor_3D()
```

The interactive figure will open with:
- 3D plot showing the phasor trajectory
- Three 2D projection plots
- Control sliders for amplitude components (Re{A}, Im{A})
- Frequency input field
- Play/Pause button with speed control

## Requirements

- MATLAB (tested with recent versions)
- No additional toolboxes required

## Author

**Shuijin Li**  
Email: lishuijin@nbu.edu.cn  
Last Updated: October 17, 2025

## Project Information

Part of the PIT (Pressure-Interpolation Tool) project, Viz module.

## License

Feel free to use and modify for educational and research purposes.

