function f = f_sg_pwo_two_photon_factor(m)
% Per spot int(I^2) / (int I)^2 of the spot its aperture makes (2x finer FFT: exact), so 2P light = light^2 x it.
% Port of Python SpotModel.two_photon_factor.
[h, w] = size(m.source);
f2 = zeros(1, 2);
for pupil = [0 1]
    src = m.source;
    if pupil
        src(m.outside) = 0;
    end
    fine = abs(fft2(src, 2*h, 2*w)).^2;
    f2(pupil + 1) = sum(fine(:).^2) / 4 / (h*w*sum(src(:).^2))^2;
end
f = repmat(f2(1), m.n, 1);
f(m.pupil_aperture) = f2(2);
end
