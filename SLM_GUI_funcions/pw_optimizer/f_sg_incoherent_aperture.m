function [ap, total] = f_sg_incoherent_aperture(reg1, xyzp, source, zero_outside)
% (each spot's aperture factor, all the light): the light a lone spot gets as a fraction of all of it: the beam's
% energy inside the pupil for a spot with depth or with Zero outside (its flat surround goes to the blocked zero
% order), else 1; all the light = SLMm * SLMn * sum(source^2) (Parseval). Port of Python
% pw_optimizer/model.incoherent_aperture. xyzp: SLM units (after the XYZ calibration), z in um.
outside = ~reg1.pupil_mask;
total = reg1.SLMm * reg1.SLMn * sum(source(:) .^ 2);
pupil_part = sum(source(~outside) .^ 2) / sum(source(:) .^ 2);
ap = ones(size(xyzp, 1), 1);
ap(abs(xyzp(:, 3)) > 1e-9 | logical(zero_outside)) = pupil_part;
end
