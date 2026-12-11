function holo_corr = f_sg_lut_apply_reg_corr(SLM_phase, reg1)
% apply lut correction for current region

% wavefront correction (if the SLM has one): added in phase, before the LUTs, wrapped to [-pi, pi)
if isfield(reg1, 'WFC_phase') && ~isempty(reg1.WFC_phase)
    SLM_phase = mod(SLM_phase + reg1.WFC_phase + pi, 2*pi) - pi;
end

% convert full phase to 256int: 256 levels per 2pi, so +pi (= 256) wraps to 0 (was clipped to 255; 12-06)
temp_holo = uint8(bitand(uint16(((SLM_phase+pi)/(2*pi))*256), 255));

if ~isempty(reg1.lut_correction_data)
    
    lut_corr = round(reg1.lut_correction_data);

    if numel(lut_corr) == 256
        holo_corr = uint8(lut_corr(double(temp_holo)+1));     % double: uint8 255+1 saturates to 255 (B8)
    else
        [SLMrm, SLMrn,~] = size(lut_corr);
        [SLMm, SLMn] = size(temp_holo);
        holo_corr = zeros(SLMm, SLMn, 'uint8');

        m_fac = SLMm/SLMrm;
        n_fac = SLMn/SLMrn;
        for n_m = 1:SLMm
            for n_n = 1:SLMn
                holo_corr(n_m, n_n) = lut_corr(ceil(n_m/m_fac), ceil(n_n/n_fac),double(temp_holo(n_m, n_n))+1);
            end
        end
    end
    % corr resuduals
    % figure; imagesc(temp_holo_corr-temp_holo)
else
    holo_corr = temp_holo;
end

end