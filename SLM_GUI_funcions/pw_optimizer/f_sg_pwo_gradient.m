function [dw, dtheta] = f_sg_pwo_gradient(m, ev, dL_dpt)
% (dL/dw, dL/dtheta) for any L(pt) with dL/dpt given, at ev (c = w.*exp(1i*theta)): exact, by the adjoint. Per depth
% dL/dphi = 2 Re(1i*x .* fft2(ifftshift(G .* conj(F)))), G = dL/dpt summed over each spot's pixels; then phi = arg S:
% dphi = Im(dS / S), so dL/dw_k = Im(e^{i theta_k} T_k), dL/dtheta_k = Re(c_k T_k), T_k = sum (dL/dphi / S) e^{i phi_k}.
% 'field': pt_k = s_in |V_in,k|^2 + s_out |V_out,k|^2, each part's adjoint on its own pixels.
% Port of Python SpotModel.gradient.
dL_dpt = dL_dpt(:);
x = m.source .* exp(1i*ev.phase);
g = zeros(size(ev.phase));                                   % dL/dphi per SLM pixel
if strcmp(m.measure, 'field')
    back = f_sg_pwo_wave_sum(m, dL_dpt * m.scale_in .* ev.v_in);
    back_out = f_sg_pwo_wave_sum(m, dL_dpt * m.scale_out .* ~m.pupil_aperture .* ev.v_out);
    back(m.outside) = back_out(m.outside);
    g = 2*real(1i*x .* conj(back));
end
for k = 1:numel(ev.focal)
    on = find((m.xyz(:, 3) == m.zs(k)) & (dL_dpt ~= 0));
    if isempty(on)
        continue
    end
    G = zeros(size(ev.phase));
    for i = on'
        G(m.masks{i}) = G(m.masks{i}) + dL_dpt(i);
    end
    back = fft2(ifftshift(G .* conj(ev.focal{k})));
    xz = x;
    if ~isempty(m.undefocus{k})
        xz = x .* m.undefocus{k};
    end
    g = g + 2*real(1i*xz .* back);
end
if m.zero_outside
    g(m.outside) = 0;                                        % the phase there is fixed at 0
end
S = ev.field;
small = abs(S) <= 1e-300;
S(small) = 1e-300;
T = f_sg_pwo_project(m, g ./ S);
theta = angle(ev.c);
dw = imag(exp(1i*theta) .* T);
dtheta = real(ev.c .* T);
end
