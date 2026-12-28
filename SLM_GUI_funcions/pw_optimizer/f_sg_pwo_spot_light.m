function pt = f_sg_pwo_spot_light(m, phase, two_photon)
% Each spot's light in an SLM phase by the centre field (Estimate intensity, Spot measure 'Centre field'): its pupil
% part + (whole-SLM spots) its surround part. two_photon: light^2 x the spot's int(I^2)/(int I)^2 (f_sg_pwo_two_photon_factor),
% = the disk's 2P averaged over where a spot falls between pixels. Port of Python SpotModel.spot_light + pipeline.estimate_intensity.
[v_in, v_out] = f_sg_pwo_spot_parts(m, m.source .* exp(1i*phase));
pt = f_sg_pwo_light(m, v_in, v_out);
if nargin > 2 && two_photon
    pt = pt.^2 .* f_sg_pwo_two_photon_factor(m);
end
end
