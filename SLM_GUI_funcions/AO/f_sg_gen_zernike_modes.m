function all_modes = f_sg_gen_zernike_modes(reg1, zernike_nm)

num_modes = size(zernike_nm,1);

xlm = linspace(-reg1.SLMm/reg1.phase_diameter, reg1.SLMm/reg1.phase_diameter, reg1.SLMm);
xln = linspace(-reg1.SLMn/reg1.phase_diameter, reg1.SLMn/reg1.phase_diameter, reg1.SLMn);
[fX, fY] = meshgrid(xln, xlm);
[theta, rho] = cart2pol(fX, fY);

all_modes = zeros(reg1.SLMm, reg1.SLMn, num_modes);
for n_mode = 1:num_modes
    Z_nm = f_sg_zernike_pol(rho, theta, zernike_nm(n_mode,1), zernike_nm(n_mode,2));
    Z_nm(rho>1) = 0;        % Zernikes are defined for rho <= 1 only (12-01: always, not the region box)
    all_modes(:,:,n_mode) = Z_nm;
end

end