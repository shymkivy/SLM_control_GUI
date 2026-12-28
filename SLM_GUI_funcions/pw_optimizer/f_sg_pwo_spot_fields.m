function V = f_sg_pwo_spot_fields(m, phase)
% The field at each spot's centre from the SLM phase (its true wave; a pupil-aperture spot, i.e. with depth or
% zero-outside, without its flat surround, which goes to the blocked zero order): GSW's feedback (Di Leonardo 2007).
% Port of Python SpotModel.spot_fields.
[v_in, v_out] = f_sg_pwo_spot_parts(m, m.source .* exp(1i*phase));
v_out(m.pupil_aperture) = 0;
V = v_in + v_out;
end
