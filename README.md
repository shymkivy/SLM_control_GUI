# SLM_microscope_GUI

GUI to control holographic imaging/stimulation microscope. 
Especially useful if you want to control subregions of the SLM
	
Author: Yuriy Shymkiv, shymkivy@gmail.com

under construction, please let me know of bugs and errors

# Installation 
1. MATLAB 2019-2022 tested (MATLAB 2020 has issues with updating graphics)
req: image processing toolbox; optimization toolbox (fmincon) only for the "Phases + weights" point-weight optimizer
2. Meadowlark BLINK software needs to be installed. Our code is  compatible with v4.857 and v3.528 for 1920x1152 SLM, and 3.519 and 4.851 for 512x512 SLM. Note, different blink versions have differences in SDK and require different initialization functions to function.
   **Adding an SDK version** (12-31): one class file. Copy `SLM_GUI_funcions/SDK/template_sdk.m` to `sdk<ver>.m` (e.g. `sdk4870.m`), rename the class, fill in its marked vendor calls (`sdk4857.m` is a complete example), and set `SDK_ver` for that SLM in `SLM_params` (`f_SLM_default_ops.m` or the rig's `f_SLM_local_ops.m`). The GUI creates `sdk<SDK_ver>` by name (`f_sg_make_sdk_obj`), so nothing else changes; an ImageGen (Meadowlark GS, Generate Hologram patterns) is `imGen<ver>.m` the same way (`imageGen_ver`). An `SDK_ver` with no class file stops with a message naming the ones there.
3. Download code and run "SLM_GUI" (SLM_GUI.mlapp) from its directory
4. Modify the "f_SLM_default_ops.m" file with the SLM parameters and calibration inputs to be used
5. The first time the GUI is run, it will create a SLM Calibration directory, with "Lut_calibration" subdirectory, into which you can place the lut files for your SLM

# Settings and what the GUI keeps

- `f_SLM_default_ops.m` (repo defaults) and `f_SLM_local_ops.m` (this rig, git-ignored) are loaded at every start. The GUI never changes them.
- `SLM_GUI_saved_state.mat` (GUI folder) keeps only what you **add** in the GUI, on top of them (12-29, as the Python GUI): pattern groups, regions added in the region editor (and the SLMs using them), region params for SLM / objective / region combinations the ops files don't have, and the dropdown choices. It is written automatically after Add / Save / Delete group, the pattern editor's Save groups, Add / Save / Delete region, and on close; and loaded at startup. No buttons.
- Changes to entries the ops files define (their regions, region params, pattern groups, the LUT / WFC choices) last until the GUI closes; the GUI says so. To keep one, change `f_SLM_local_ops.m`, or save a group / region under a new name. An entry in the file named like an ops one is not loaded (the ops files win; listed at startup).
- If the startup load fails, the error is shown and nothing is saved during that session (so the file is not overwritten).

# Calibrations to do:
1. Align the laser polarization to SLM
2. LUT calibration, global plus global/regional correction if using different wavelengths simultaneously
3. XYZ affine transform calibration for coordinate rotation, beam xyz offset for alignment of two beams, and axial x/z and y/z offsets
   - Lateral calibration GUI, "Correct current calib": take the bead images with the current XYZ calibration applied; the saved matrix is then the fitted correction followed by the current one. The current matrix is the one for the GUI's SLM + objective + Current region. Off = calibrate from scratch (bead images without XYZ calibration).
4. Adaptive Optics corrections (with large image of SLM at pupil plane can have significant z dependent aberrations)

# LUT calibration and correction
SLM will require a LUT calibration file, either global(.lut) or regional(.txt) that will be specific to a wavelength. Lut scripts in the SLM_calibration_scripts folder can be used to generate global/regional lut. Note, with regional (.txt) lut SLM upload speed will be slowed down by 1-2ms if not using triggering.
LUT calibration file should be placed in 'SLM_calibration/lut_calibration/' dir. In 'f_SLM_default_ops.m' (or the rig's 'f_SLM_local_ops.m') it can be specified under 'SLM_params(1).lut_fname' parameter.
LUT correction files can be used to load corrections to hologram ahead of application of LUT calibration file. This allows the use of single global lut and multiple wavelengths in different regions of SLM by applying local correction for each wavelength. Also using lut correction with global lut can speed up upload time by avoiding regional(.txt) lut.
LUT correction files for each LUT calibration file should be placed in a subdirectory with the name of LUT calibration file 'SLM_calibration/lut_calibration/linear/'
`SLM_lut_s1_run_calibration.m` with `ops.lut_correction_fname` set (calibrating on top of a correction): the prior correction is applied exactly as the GUI applies it (same region orientation). Before 11-06 it was applied upside-down, so corrections made that way (e.g. the `corr2` files) were measured with a mirrored prior.
`SLM_lut_s23_from_photodiode_region.m` (photodiode run → LUT corrections): a 1-region run also writes a new `.LUT`, built from the LUT used during the run, read from `lut_dir` (setting at the top; empty = the LUT folder saved in the data, which may be another PC's path). A prior correction's grid size is taken from its array, so older `_sub_region_corr.mat` files that say 8×8 for any grid still work; new ones save the real grid. Data files from 2021 (SLM fields stored on `ops` itself) are read too.
The LUT dropdown loads the chosen LUT on the SLM and switches the LUT correction list to that LUT's folder; Activate then also uses that LUT. A region whose LUT correction isn't in the new LUT's folder is set to none (printed); switching back does not restore it (pick it again in the region editor).

# Parameters

Basic parameters may need to be changed inside "f_SLM_default_ops.m" (rig-only changes: "f_SLM_local_ops.m")
1. SLM needs to be installed (BNS 1152x1920). SDK path needs to be correct inside "f_SLM_initialize.m" file
2. Default lut file specified by "ops.lut_fname" needs to be present in '\SLM_microscope_GUI\SLM_calibration\lut_calibration\' directory
3. "ops.effective_NA" effects the defocus distance and needs to be adjusted for specific objective (calibrate with beads)
4. "ops.NI_DAQ_dvice" channel name and appropriate AO, AI, and counter channels need to be specified and connected to 2p microscope. "End of Frame" trigger from microscope goes into counter and used for fast updating of SLM patterns following the end of frames. AO from DAQ controlled by GUI goes into microscope trigger in (for scanning with triggering of every frame). AI channel will be used to read what stimulation pattern is supposed to be uploaded at the time of scan.
5. There is a "default roi list" which refers to regions of the SLM that will be used independently. Each region will need a "lateral_affine_transform" file located in "\SLM_microscope_GUI\SLM_calibration\xyz_calibration\", otherwise erase the specified file names.
5b. Wavefront correction (WFC, Meadowlark's flatness file): set `SLM_params(idx).WFC_fname` (an 8-bit grayscale image of the SLM's full size, in the LUT folder) (`''` = none, the default for every SLM) and `WFC_wavelength` (nm it was measured at; `[]` = read from "at<nm>" in the file name, e.g. "at1064"; a WFC with neither is refused). It is loaded with the calibrations and added **in phase, before the regional LUT correction and the SLM's LUT**, scaled to each region's wavelength (WFC_wavelength / region wavelength), so every uploaded, scanned, AO and Zernike pattern includes it (not added at write time; not the Blank, which is all 0 since 12-31). The **WFC dropdown** (Parameters tab, next to LUT) lists the files in the LUT folder with "WFC" in the name; choosing one sets it for the SLM in use (wavelength from "at<nm>" in the name, else `WFC_wavelength`) and re-uploads the current pattern; a file that doesn't match the SLM size is refused and the dropdown goes back; None = no WFC. The choice lasts the session (the startup default is `WFC_fname`). LUT calibrations are done without it. AO corrections made without the WFC already include the SLM's low-order flatness error: with a WFC, redo the AO calibration with it on. The AO tab's test-hologram "Upload hologram" sends the raw phase (no LUT correction, no WFC).
6. "Output SLM external trigger" (Parameters tab): the SLM controller sends a trigger-out pulse with each image write (Write_image external pulse flag); kept across Activate and SLM switches. Off at startup.
   SLM type: the GUI starts with "ops.SLM_type". The SLM type dropdown switches to another SLM from "SLM_params": SDK, LUT, image size and buffers, regions and corrections all follow; if the SLM was active, the old one is closed, the new one activated and blanked. If the new SLM's SDK can't be set up (SDK folder / LUT missing), it stays on the old one and prints why.
7. Regions per SLM: the region list is shared; each SLM uses the ones in its "SLM_params.regions_use" (e.g. BNS512: only 'Full SLM'). Region parameters (NA, wavelength, correction files, "Zero outside phase diameter") are stored per SLM + objective + region; edits in the region editor take effect after "Save region".
   - (until 12-29) "Save ops" / "Load ops" wrote / read "SLM_GUI_local_ops.mat"; now automatic, `SLM_GUI_saved_state.mat` (above). Then: in the GUI folder (regions, region parameters, pattern groups, selections). Load keeps only the regions the current SLM uses and prints what it changed (a saved region or group this SLM doesn't use is not selected).
   - A pattern group made for a region the current SLM doesn't use can't be selected: the GUI prints why and stays on the shown group.

# XYZ patterns
There are 3 levels of organization
1. Each point in XYZ has its own index
2. Pattern is a collection of points that will be generated simultaneously
3. Pattern group is a collection of patterns that can be uploaded in some sequence during a scan and with stimulation.  

The View phase / View fft buttons show the hologram Upload would send (XYZ calibration applied, AO not). To see the pattern without the XYZ calibration (spots at the typed coordinates), turn Apply XYZ calibration off.

**Pattern groups:** Add group makes a new group from the table (named by Group name, unique, for the Current region); Save group stores the table into the shown group (and renames it); Delete group removes it. They are kept automatically (see "Settings and what the GUI keeps"); a group defined in the ops files keeps changes only until the GUI closes (said).

**Apply PW correction with GS / NOVO** (01-01, as the Python GUI): the methods that balance the spots themselves (global_GS_Meadowlark, global_GS_WallerLab, the NOVO_CGH methods) take I_targ1P / PW at each target while Apply PW correction is on (beam-dump rows x 1; `f_sg_xyz_gen_SLM_phase`, says so in the command window): PW is the SLM's fall-off after the hologram is made, and their input is the only place it can go. Superposition keeps W_est (the optimizers compensate PW). Before 01-01 they got I_targ1P without PW. Check: `SLM_GUI_python/tests/matlab/waller/run_pw_self_balancing_check.m`.

**Estimate Intensity** (button): fills I_est for every pattern by the **EI Method** (below), with the hologram as uploaded but no AO; with Apply PW correction on, x the point-weight map at each spot (PW^2 for I_est = I^2 (2P)); beam-dump rows x 1. Units: ~ the fraction of the SLM's light. The optimizers write I_est too.

**Auto** (`EstimateAutoCheckBox`, next to Estimate Intensity, 12-29): when ticked, Estimate intensity re-runs on every pattern after a table edit, Set I_targ = 1, the I_targ 2P box, a pattern group shown, ticking it, or the EI Method / point size / I_est 2P controls (their callbacks: `f_sg_auto_estimate(app);`). MATLAB waits while it runs: instant with Incoherent, ~0.1-1 s per pattern with Centre field, seconds with Disk; the time is printed. Optimize writes its own I_est.

**W_est and I_targ stay linked** (12-29): typing I_targ sets that row's W_est = sqrt(I_targ1P); typing W_est sets its I_targ = W^2 (W^4 with I_targ = I^2 (2P)); both reset its theta. Toggling the I_targ 2P box (its ValueChangedFcn, f_sg_itarg_2p_changed) moves the rows on the rule to the new rule and keeps optimized / typed rows (said: optimize again).

**Set I_targ = 1** (button under the table; replaced Update W_est 12-29, as the Python GUI): I_targ = 1 in every row, W_est from the rule, theta 0, beam-dump rows removed: equal spots, no optimization (re-picking the saved group undoes it).

**theta column** (read only, radians): each spot's phase set by the Phases + weights point-weight optimizer (0 = none). Only the differences between spots matter. Superposition uploads and scans use `W_est .* exp(1i*theta)`; random_superposition uses the stored theta instead of its random phases; the other methods set their own phases and ignore it (said in the command window). It is reset to 0 when the spot moves (X / Y / Z edited), when I_targ is typed, by Set I_targ = 1 and by the Basic optimizers (they set W only). Tables and saved states from before it simply have theta 0.

**Point-weight optimizer** (dropdown `OptimizerDropDown`, label Optimizer; run by **Optimize** (`OptimizeButton`, f_sg_pwo_optimize) on the **Scope** (`ScopeDropDown`: Within patterns, Within selected patterns, Across patterns), 12-29, which replaced the Optimize W_est within / across pat buttons): "Incoherent" (12-29, first in the list, as the Python GUI): instant, a formula on the Incoherent model: W^2 ~ I_targ1P / (aperture x PW); across, the level and each dump's W by formula (`pw_optimizer/f_sg_pwo_incoherent`); its I_est is then Estimate intensity's (the EI Method). Right for random patterns of several spots, wrong for grids, lines and a few unequal spots. "Basic" is the original W-only optimizer. "Phases + weights" (`SLM_GUI_funcions/pw_optimizer/`, needs the Optimization Toolbox) runs GSW, then fmincon (SQP) on each spot's W and theta, so grids and lines come out even (Basic struggles with symmetric patterns). Both use the current region, Point size, Use gaussian beam amp and the region's point-weight map; Both aim at I_targ with the I_targ 2P box applied (I_targ1P; 12-29: Basic used I_targ as typed), divided by the point-weight map; Basic in the units its loop simulates (I_est = I^2 on: 2P). Both run through one path (12-29, `pw_optimizer/f_sg_pwo_table`: f_sg_pwo_inputs -> Basic f_sg_pw_basic, its original loops unchanged, or Phases + weights f_sg_pwo_phases -> f_sg_pwo_write). Within patterns: every group on its own; Within selected patterns: the selected rows' groups (none selected: nothing done, said); beam-dump rows (Idx 999 at the region's beam dump X/Y, Z = 0: f_sg_is_dump; since 12-29 the Idx too, so a target placed at the dump stays a target) are held by both (Basic drove them to 0 before 12-29, so Within after Across lost the dumps). Across: every spot at one level (set by the most demanding spot); each group above it gets a new beam-dump row (Idx 999; a target within Point size of the dump gets a warning naming its Idx: its light and the dump's overlap; its I_targ = W^2, W^4 with the I_targ 2P box: the light it takes, linked to its W like any row, never a target) that takes the extra light, replacing the old dump rows. Writes W_est, theta and I_est (W_est always >= 0: a negative W from Basic is written as |W| with theta + pi, the same field, so uploads and scans accept it) and prints each group's error, uniformity, efficiency and zero order. Every I_targ must be > 0 except dump rows. The dropdown starts on Basic (items, default and tooltip set in f_sg_initialize_GUI_params).

**EI Method** (dropdown `EIMethodDropDown`, XYZ patterns tab): how each spot's light is measured by Estimate intensity (I_est) and by Phases + weights (its optimization and reports). "Incoherent (split by I_targ)" (12-29, as the Python GUI): no simulation, instant: the light without interference divided over the pattern's spots, each its W^2 share x its aperture (spots with depth or Zero outside get only the beam's energy inside the pupil) x pi/4 with 2+ spots (`pw_optimizer/f_sg_incoherent_light`); right for random points (~5-10 %), not for grids and lines (interference); a pattern with optimized phases (theta) is measured by Centre field instead, said; after Basic, judge its W with Disk or Centre field (Incoherent misreads W raised to fight interference: even spots look uneven; Estimate prints a note naming such patterns, not for the Incoherent optimizer's own W); with it Basic measures by Disk and Phases + weights by Centre field, each said. "Disk" (the original): the simulated focal plane's light within Point size of each target; the FFT samples a spot ~1 pixel wide, so the sum changes with where the spot falls between pixels (~6 % at a 3-pixel radius, 9-15 % at 1-2 pixels). "Centre field": the field at each target's exact centre times its spot shape (Di Leonardo 2007; no point size, no pixel grid, faster); a spot with depth (or Zero outside on) is made by the pupil only and the flat light around it goes to the (blocked) zero order. With I_est = I^2 (2P), Centre field gives the 1P value squared times the spot's int(I^2)/(int I)^2. Basic measures by Disk only and is refused on Centre field. A missing or renamed EI Method / Optimizer dropdown is an error, never a silent default (12-29). Starts on Disk (items set in f_sg_initialize_GUI_params); Estimate intensity uses the theta column (the hologram as uploaded). With Apply PW correction on, I_est is multiplied by the point-weight map at each spot in I_est's units (f_sg_pw_factor: PW for a 1P I_est, PW^2 for I_est = I^2; with PW sqrt 2P off the map is the measured 2P one, so its square root for 1P); beam-dump rows are not multiplied, as the optimizers treat them (12-29; before, a 2P I_est got PW once and dump rows got PW).

**NOVO-CGH methods** (XYZ method dropdown, `NOVO_CGH_*_WallerLab`): the vendored package's gradients were fixed 12-30 (`SLM_GUI_funcions/NOVO-CGH-master/function_FunObj_VarI / _VarIEuclid / _TPEuclid.m`, its Readme.txt lists the change): the same costs, their true gradients. The package's own gradient is kept for tests only (`System.gradient = 'original'`; the GUI never sets it). When the hologram will be 0 outside the pupil (a target with depth, AO, or Zero outside phase diameter), global GS, NOVO and the Make disks hologram optimise with the beam cut at the pupil (`System.source .* reg1.pupil_mask`, 12-30; as `f_sg_get_beam_amp` did 2023-08 to 2025-01): their design then does not rely on pixels the zeroing removes (benchmark: NOVO VarI disks 26 -> 3-6 %, GS 29-39 -> 15-30 % variation within a disk). Simulations keep the full beam. VarIEuclid / 2PEuclid: not for unequal brightness on several planes (each plane normalised by its own light). Make disks with superposition: fast, each disk's total close to I_targ, but speckled inside (~45-58 % variation; multiplying one disk hologram into the targets loses its flatness, a flatter NOVO-made disk hologram barely helps); for even disks use NOVO VarI (3-6 %, ~1-2 min), which optimises the whole pattern. The disk hologram stays global GS (the phase_synthesis_disk_method default).

# Scan
Here one can select a saved pattern group for volumetric and/or multiplexed imaging.

Which scan runs depends on two settings:
- **Imaging pattern** (`PatternDropDownCtr`)
- **Stim pattern** (`PatternDropDownAI`), with its **stim control source**: AI input or Custom stim

The SLM uses two cues:
- **When to change the imaging plane:** the microscope's "End of Frame" (EOF) trigger.
- **Which stimulation pattern to show:** an AI voltage, or a custom stim trace.

The stim choice is independent of the imaging plane. But both regions are on one SLM, so every change is a single full-frame upload with both halves. Every combination (plane × stim) is precomputed before the scan starts.

**DAQ interface:** `ops.NI_DAQ_interface` in `f_SLM_default_ops.m`:
- `'auto'` (default): the new `daq("ni")` interface on MATLAB R2020a or newer, otherwise the old `daq.createSession`;
- `'session'` / `'daq'`: force one. If a scan behaves differently with the new interface, set `'session'` to get the previous behaviour back.

`app.DAQ_session` is an `f_sg_DaqIF`, which offers the same `inputSingleScan` / `outputSingleScan` / `resetCounters` for both interfaces, so the scans don't depend on the interface.

**DAQ channels:** Initialize DAQ prints the interface and the channels it got (e.g. `DAQ (daq interface) channels: ctr0 + ai0 + ao0`). If a channel fails, it prints the reason. Each scan checks the ones it needs before it starts (`f_sg_daq_require`), and otherwise says which channel is missing and doesn't start:
- imaging, Trigger to GUI / both, and the Zernike scan: the counter;
- stim modes: AO (stim marker), plus AI for AI input;
- AO optimization: AO (trigger), plus the counter except for 'Per frame trigger (no counter)'.

The AI value is read wherever it sits among the inputs (`f_sg_daq_status`), so stim still works if the counter channel couldn't be added.

Imaging only, **Trigger type** dropdown:

| Trigger type | Cue | Wiring | Function | Status |
|---|---|---|---|---|
| **Trigger to GUI** | each EOF edge advances the DAQ counter; the GUI then uploads the next plane, and the SLM shows it at its next refresh | microscope EOF → DAQ counter (`ctr0`) | `f_sg_EOF_Zscan` | **standard, used for experiments** |
| Trigger to SLM | the next plane is preloaded with the SLM trigger armed (`sdkObj.wait_For_Trigger = 1`); the SLM flips on EOF by itself, `ImageWriteComplete` = 0 tells the GUI, which preloads the one after | microscope EOF → SLM trigger input; no DAQ | `f_sg_EOF_Zscan_trig(..., 0)` | fixed 11-04 (before, the trigger was never armed) |
| Trigger to both | as Trigger to SLM, and after every flip the DAQ counter must equal the flip count; a missed or extra trigger stops the scan (the data so far is saved, with the reason in `scan_data.stop_reason`) | EOF → SLM trigger input **and** DAQ counter | `f_sg_EOF_Zscan_trig(..., 1)` | fixed 11-04 (before, it crashed on start) |

In both trigger modes, the trigger is turned off again however the scan ends, and scans per frame is 1. A fault stops the scan with a message instead of a MATLAB error: a missed or extra trigger, a first upload that doesn't complete, or an unknown `ImageWriteComplete` code. The file is still saved and the SLM restored; `scan_data.stop_reason` says why ('' = finished, 'aborted' = button released).

Stim pattern selected (the stim pattern list gets a "blank" first entry: the beam pointed at `beam_dump_xy`):

| Mode | Cue | Function | Notes |
|---|---|---|---|
| Stim only, AI input | `round(V + 1)` → pattern: 0 V = blank, 1 V = pattern 1, … | `f_sg_stim_scan` | runs until the Initialize imaging button is released; AO out = 5 V while a stim pattern (not blank) is on, 0 V at start and end; voltages outside the range clamp to the first/last pattern |
| Stim only, Custom stim | 1 ms trace from the pattern timing settings (delay, duration, interval, jitter, repeats, order) | `f_sg_stim_scan_custom` | runs until released; AO out = 5 V while a stim pattern (not blank) is on |
| Imaging + stim, AI input | counter for planes, `round(V/5·(N−1))` for stim (levels spread over 0–5 V) | `f_sg_EOF_Zscan_stim` | 0 V = blank; out-of-range voltages clamp; AO out = 5 V while a stim pattern is on |
| Imaging + stim, Custom stim | counter for planes, trace starts at the first EOF | `f_sg_EOF_Zscan_stim_custom` | |

DAQ channels are set in `f_SLM_default_ops.m` (`NI_DAQ_*`):
- **counter:** EOF edges, edge count on the NI default terminal of `ctr`;
- **AI:** single-ended, ±10 V, the stim voltage;
- **AO:** trigger out to the microscope (AO scans) / stim indicator (stim modes).

The SDK's "image write complete" check waits up to the SDK timeout (5 s) when nothing is pending, so it is not used in the working modes.

However a scan ends (done, error, Ctrl+C), the Initialize imaging button is released, the lamp goes grey, the DAQ AO goes to 0 V and the SLM goes back to the image from before the scan. On an error the GUI prints "Scan failed: …", saves `mpl_scan_<time>_FAILED.mat` (patterns, settings, error report; not the frame times) and shows the full error. Scans over 2 GB are saved as MAT v7.3.

# Generate Hologram
This is designed to upload any of the provided holograms to any region of SLM. 
1. select the pattern and parameters
2. Press "Preview Hologram" (makes it for the current region and shows it)
3. Press "Upload Hologram" (makes it the same way and uploads it)

# Adaptive Optics:
AO auto optimization scan explained:

Process:
1. SLM GUI sends trigger to 2p software (e.g. PrairieView)
2. microscope scans single frame and saves as tiff slice
3. SLM GUI waits for tiff to appear and loads it
4. SLM GUI analyzes PSF, updates SLM, and sends next trigger.

Setting up:

On SLM_GUI side:
1. connect two computers through local network and provide folder path with saved tiff files to "Scan frames dir path"
2. Move to desired Z through XYZ patterns window
3. Fill zernike table with appropriate number of modes.
4. Select the number of iterations to scan 
5. Adjust "Post scan delay" to long enough period (+.5sec for 16 ave and +.8sec for 32 ave for PrairieView). SLM_GUI needs to wait this extra time because the microscope software cannot keep up with imaging with every frame being triggered

On microscope side (works with PrairieView):
1. Set scan with triggering every frame, preferably averaging 16 or 32.
2. Set number of frames to value specified in "Num scan frames" in SLM_GUI
3. Each frame is saved to a directory as separate slice
4. Connect SLM_GUI DAQ AO channel to microscope trigger in
5. Connect microscope "End of Frame" triggers to SLM_GUI DAQ counter channel.

To start:
1. Start microscope scan, which will be waiting for trigger
2. press "Start optimization scan" in SLM_GUI

Trigger pacing (`f_sg_scan_triggered_frame`; settings in `f_SLM_default_ops.m`, `AO_params`):
- The Scan type decides. 'Per frame trigger (no counter)' = post scan delay only, the counter is ignored (as before), and a missed trigger shows up as "Waiting for frame N of M". 'Per frame trigger' (and the T-series types) also wait for each frame's EOF on the DAQ counter.
- The counter types stop at the start if the counter isn't the first DAQ channel. On the first trigger of a run they check the EOF cable: a new frame file but no EOF → "the microscope EOF cable is not connected".
- Any type stops at the start if the DAQ AO channel (the trigger) isn't initialized.
- **Trigger timeout** field (AO auto optimization scan panel, start value `trigger_miss_timeout_s`, default 0):
  - **0 = never resend**: the GUI waits for the EOF and prints "No EOF N s after the trigger … still waiting" every 5 s. Long averaged frames (30–120 averages, several seconds) are safe; a real skip shows up where it happened.
  - **> 0**: no EOF this long after a trigger → the trigger was missed, resend. It must be longer than your longest frame, or a slow frame is resent and may be recorded twice.
  - Each batch prints "longest trigger -> EOF … s" to help choose it (about 2× that). Read live, like Post scan delay.
- `trigger_max_resends` (5): then the run stops ("microscope not responding").
- `frames_per_trigger` (0 = unknown): EOFs one trigger produces; set it to the number of averages if PrairieView sends an EOF per raw frame. The GUI then waits for the whole averaged frame, the post scan delay only has to cover the re-arm, and an extra EOF (frames out of step with patterns) or a frame that stops halfway stops the run.
- Tuning: the safe setting is a long Post scan delay with Trigger timeout 0. To go faster: set `frames_per_trigger`, set Trigger timeout to about 2× the printed longest trigger → EOF, then lower Post scan delay until misses appear.
- While waiting for the frame files, the GUI prints "Waiting for frame N of M" every 5 s. Releasing **Start optimization** stops any wait (the scans' abort): completed iterations are saved, and Continue scan resumes. **Continue scan** (checkbox) starts with the iteration after the last completed one and keeps the earlier corrections; with the same optimization method it also continues the schedule (Zernike order, step size, Sequential mode order), otherwise it prints that the schedule starts over. Set Num iterations above the completed count.
- Frames are matched to patterns by file position, so the folder must hold exactly the expected number of files before and after each batch. One extra (a frame recorded twice, a stray file) stops the run: "extra frame file(s) … frames would no longer match patterns".
- The bead is tracked in a **Bead window size** square that follows it (size + 1 px, centred on the bead; an odd value is rounded down to even). If the bead drifts near the image edge, the part of the window outside the image is filled with the frame's background (median) and the run continues; once the bead centre leaves the image it stops ("Bead left the image …"), completed iterations saved.
- The per-mode fit figures during an optimization are saved as data too: `ao_data.mode_data_all{iteration}` in the run file (gradient methods: `mode_weight_int` = [mode, weight, intensity] per scan plus the fit settings and chosen step per mode; Grid search: its mode data). Any mode of any iteration can be re-plotted from the file: `SLM_calibration_scripts/AO/AO_plot_run.m` (set the file or pick it, optionally iterations / modes, press Run): one figure per iteration with a subplot per mode, as live, plus a summary of chosen step and intensity gain per mode across iterations.
- **Scan Zernike**: each frame = the current hologram (from the last XYZ upload, without AO) + the region AO if Apply AO is on + the table mode × weight. The current target must be a single point.
- **Fit corrections** (AO panel): "modes to fit" is a list of mode numbers, e.g. `6 8 12` or `1:12`; only those modes are fit across depths (empty = all). A fit needs corrections from at least 2 depths, and per mode at 2 or more depths.

**Scan type** dropdown (AO auto optimization scan panel; `f_sg_AO_acquire_frames`; settings in `AO_params`). The x/y align, mode scans, corrections check and refocus stacks all go through it:

| Scan type | PrairieView | GUI | Notes |
|---|---|---|---|
| Per frame trigger (no counter) (default; the original) | triggered frames, averaging on | 1 trigger per pattern + post scan delay | no counter needed |
| Per frame trigger | triggered frames, averaging on | 1 trigger per pattern, waits for its EOF (Trigger timeout, `frames_per_trigger`) + post scan delay | needs the DAQ counter + EOF cable |
| Batch T-series | T-series of `tseries_frames` frames, started by trigger, **averaging off** | 1 trigger per T-series; the SLM switches every `frames_per_pattern` EOFs; the last frame of each T-series is padding; long batches are split | needs the DAQ counter and a PrairieView T-series that starts on a trigger (each triggered T-series is converted to TIFF when it ends); a different number of frames stops the run; post scan delay = re-arm wait between T-series |
| Free-running T-series | one long T-series, **averaging off**, not running when you press Start | starts the T-series once (x/y align); the SLM switches every `frames_per_pattern` EOFs; file = start file count + EOF number | **not usable yet**: PrairieView converts a T-series to TIFF only when imaging ends, so this needs a raw-data (RAWDATA) reader; it stops with that message. Logic tested with a fake that writes TIFFs live |

In the T-series types the GUI averages each pattern's frames after dropping the first `drop_first_frames` (default 1). The frame during which the SLM switches is mixed. The refocus / corrections schedule counts patterns, as in the original. Tested with a fake PrairieView (`SLM_GUI_python/tests/matlab/ao_acquire/run_ao_acquire.m`).

# Associated article:

Yuriy Shymkiv and Rafael Yuste, "Aberration-free holographic microscope for simultaneous imaging and stimulation of neuronal populations," Opt. Express 31, 33461-33474 (2023).
https://doi.org/10.1364/OE.498051

# Licence
MIT (`LICENSE`). Third-party code under its own licence: `SLM_GUI_funcions/NOVO-CGH-master` (the Waller lab NOVO-CGH package, MIT, its own `LICENSE`).
