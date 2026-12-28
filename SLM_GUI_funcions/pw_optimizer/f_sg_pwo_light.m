function pt = f_sg_pwo_light(m, v_in, v_out)
% Each spot's light from its centre-field parts ('field'): s_in |V_in|^2 + (whole-SLM spots only) s_out |V_out|^2.
% Port of Python SpotModel._light.
out = m.scale_out * abs(v_out).^2;
out(m.pupil_aperture) = 0;
pt = m.scale_in * abs(v_in).^2 + out;
end
