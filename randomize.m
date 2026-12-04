function picks = randomize(total, n)
% picks n different squares out of total (no repeats)
%   total - number of squares on the grid (40)
%   n     - how many squares to pick
%   picks - the square numbers that got picked, in random order

order = randperm(total);   % mixes up 1 to total
picks = order(1:n);        % keep the first n

end
