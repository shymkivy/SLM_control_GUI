function ev = f_sg_pwo_evaluate(m, c)
% One model evaluation for spot coefficients c = w.*exp(1i*theta): the superposition S, the SLM phase (arg S, 0 outside
% the pupil with zero-outside), each spot's energy pt (= f_sg_simulate_intensity on that phase), the zero order (light
% within point size of (0, 0) at z = 0), all the light, and the per-depth focal fields (kept for the gradient).
% 'field': pt from each spot's centre field (ev.v_in / v_out kept for the gradient), the zero order the field at
% (0, 0), no focal planes. Port of Python SpotModel.evaluate.
ev.c = c(:);
ev.field = f_sg_pwo_field(m, c);
ev.phase = angle(ev.field);
if m.zero_outside
    ev.phase(m.outside) = 0;
end
x = m.source .* exp(1i*ev.phase);
if strcmp(m.measure, 'field')
    [ev.v_in, ev.v_out] = f_sg_pwo_spot_parts(m, x);
    ev.pt = f_sg_pwo_light(m, ev.v_in, ev.v_out);
    ev.focal = {};
    ev.zero_order = m.peak_scale * abs(sum(x(:)))^2;
    ev.total = m.total;
    return
end
ev.pt = zeros(m.n, 1);
ev.focal = cell(numel(m.zs), 1);
ev.zero_order = 0;
ev.total = 0;
for k = 1:numel(m.zs)
    xz = x;
    if ~isempty(m.undefocus{k})
        xz = x .* m.undefocus{k};
    end
    F = fftshift(fft2(xz));
    ev.focal{k} = F;
    I = real(F).^2 + imag(F).^2;
    for i = find(m.xyz(:, 3) == m.zs(k))'
        ev.pt(i) = sum(I(m.masks{i}));
    end
    if m.zs(k) == 0
        ev.zero_order = sum(I(m.zero_mask));
        ev.total = sum(I(:));
    end
end
end
