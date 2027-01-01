function theta = f_sg_random_target_phases(n, seed)
% random_superposition (12-01): one phase per target, 2*pi*U[0,1), from Mersenne Twister seeded with seed
% (0..4294967295). Own stream, so the global rng is untouched. Same draws as Python's
% core/holography/xyz_methods/random_superposition.py (numpy RandomState = mt19937ar; checked 12-01)
% Seed 0 (the default): RandStream('mt19937ar', 'Seed', 0) seeds the twister with 5489, the generator's standard
% default (rand gives 0.8147, 0.9058, 0.1270 = Seed 5489); every other seed is used as given. numpy's
% RandomState(0) uses 0 as is, so Python converts 0 -> 5489 (target_phases, 12-29). Seeds 0 and 5489 give the same
% phases in both GUIs.

if seed < 0 || seed > 2^32-1 || seed ~= round(seed)
    error('random_superposition_seed must be a whole number 0 to 4294967295, got %g', seed);
end
s = RandStream('mt19937ar', 'Seed', seed);
theta = 2*pi*rand(s, n, 1);

end
