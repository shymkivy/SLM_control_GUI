function phase = f_sg_pwo_slm_phase(m, c)
% The SLM phase only (no focal planes): arg S, 0 outside the pupil with zero-outside. Port of Python SpotModel.slm_phase.
phase = angle(f_sg_pwo_field(m, c));
if m.zero_outside
    phase(m.outside) = 0;
end
end
