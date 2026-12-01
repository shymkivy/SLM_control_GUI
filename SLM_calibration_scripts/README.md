# SLM calibration scripts

Scripts run outside the GUI: open a script, set the values at the top, and run it (most go section by section). Shared helpers are in `calibration_functions/`.

## lut/ — LUT calibration (global `.lut` + per-region LUT corrections)
| Script | Does |
|---|---|
| `SLM_lut_s1_run_calibration.m` | Step 1: drives the SLM through the gray levels per region and records the photodiode (or TLDC camera) signal. With `ops.lut_correction_fname` set, it calibrates on top of that correction. Photodiode only (camera mode is not working); DAQ device from `ops.NI_DAQ_dvice`, input `photodiode_ai`. |
| `SLM_lut_s23_from_photodiode_region.m` | Steps 2–3, photodiode data: smooths the traces, fits the phase per region and writes the LUT correction (a 1-region run also writes a new `.lut`). |
| `SLM_lut_s2_from_tcam.m`, `SLM_lut_s3_from_tcam.m` | Steps 2–3, camera data: zero / first order intensity per gray level → `raw<N>.csv`, then the fit → `computed_*.mat`. |
| `make_linear_lut.m` | Writes a linear `.lut` (the default path is the 1920's LUT in use, which it overwrites). |
| `plot_lut_corr.m` | Plots saved LUT corrections side by side. |

## AO/ — adaptive optics
| Script | Does |
|---|---|
| `AO_correction_fit.m` | AO optimization runs at several depths → the AO correction file the GUI loads. |
| `AO_plot_run.m` | Re-draws the per-mode fit figures of a saved AO run. |
| `psf_analyze.m` | Bead PSF z-stacks: lateral / axial FWHM and intensity, with or without AO. |

## xyz/ — coordinate calibration
| Script | Does |
|---|---|
| `SLM_calibration_lateral_affine.m` | XY affine transform from bead images named by displacement (`X_20`, `Y_-50`). The GUI's lateral calibration does the same interactively. |

## point_weight/ — point weight calibration
| Script | Does |
|---|---|
| `SLM_spatial_weight_calib.m`, `SLM_spatial_weight_calib2.m` | Point intensity vs position / weight from a scan movie + CCD trace. Need `bigread` (AC_2p_analysis `s1_functions`, outside this repo). |

## wfc/ — wavefront correction
| Script | Does |
|---|---|
| `SLM_wavefront_corr_change_wavelength.m` | Rescales a Meadowlark WFC image measured at one wavelength to another (unwrap + scale). |

## zero_order/ — zero-order suppression
| Script | Does |
|---|---|
| `SLM_zero_order_calibration.m` | Records the zero-order intensity vs blank level / weight per region (photodiode). |
| `SLM_zero_order_fit.m` | Plots a zero-order run and marks the minimum per region. |

## tools/ — rig checks and file maintenance
| Script | Does |
|---|---|
| `SLM_rig_write_timing.m` | With the GUI running: times SLM writes and DAQ counter reads on the rig. |
| `run_fix_mat_pointers.m` (+ `fix_mat_pointers.m`) | Re-saves `.mat` files that hold C library pointers so they load without warnings. |

## old/
Superseded or one-off analyses, kept for reference; not maintained (2020–23 LUT tools for Meadowlark's software, offline Zernike / PSF analysis from before the GUI optimizer, scratch tests).
