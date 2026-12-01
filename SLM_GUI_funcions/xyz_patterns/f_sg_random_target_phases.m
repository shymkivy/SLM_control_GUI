function theta = f_sg_random_target_phases(n, seed)
% random_superposition (12-01): one phase per target, 2*pi*U[0,1), from Mersenne Twister seeded with seed
% (0..4294967295). Own stream, so the global rng is untouched. Same draws as Python's
% core/holography/xyz_methods/random_superposition.py (numpy RandomState = mt19937ar; checked 12-01)

if seed < 0 || seed > 2^32-1 || seed ~= round(seed)
    error('random_superposition_seed must be a whole number 0 to 4294967295, got %g', seed);
end
s = RandStream('mt19937ar', 'Seed', seed);
theta = 2*pi*rand(s, n, 1);

end
