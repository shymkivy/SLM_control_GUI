function phase = f_sg_zero_outside_pupil(phase, reg1, which)
% Phase 0 outside the pupil circle (rho > 1, reg1.pupil_mask) for slices `which` of phase (SLMm x SLMn x N;
% default all). Defocus and Zernikes are only defined for rho <= 1 (12-01, as Python core/pipeline.py): any
% hologram part with defocus (z on the SLM ~= 0) or Zernikes (AO, Zernike scans) is 0 there whatever the
% region's 'Zero outside phase diameter' box, so its outside light goes to the zero order (blocked)
if nargin < 3
    which = true(size(phase, 3), 1);
end
outside = ~reg1.pupil_mask;
for k = find(which(:))'
    slice = phase(:,:,k);
    slice(outside) = 0;
    phase(:,:,k) = slice;
end
end
