function chimpGame
% CHIMP MEMORY TEST - basic version
% Group 23 - Sandbox Project
% Numbers show up on the grid. Remember where they are, then click
% the squares in order (1, 2, 3 ...) after the numbers get hidden.
% All the game info is kept in one structure called S. It is stored
% inside the window with guidata so every callback can get it back.

% different random numbers every time the game is run
rng('shuffle');

% ---------- starting values for the game ----------
S.level = 0;          % current level number
S.numCount = 4;       % how many numbers are on the grid this level
S.memTime = 5;        % seconds the player gets to memorize
S.strikes = 0;        % mistakes made so far
S.maxStrikes = 3;     % mistakes allowed before game over
S.score = 0;          % total points
S.nextNumber = 1;     % the number the player has to click next
S.state = 'ready';    % ready, memorize, recall, between or over
S.numberGrid = zeros(5,8);  % 0 = empty square, otherwise the number on it
S.timer = [];         % timer that hides the numbers

% ---------- make the window ----------
S.fig = figure('Name','Chimp Memory Test','NumberTitle','off', ...
    'MenuBar','none','ToolBar','none','Color','w', ...
    'Position',[200 200 700 420],'CloseRequestFcn',@closeGame);

% top line: level, score and strikes
S.status = uicontrol(S.fig,'Style','text','Units','normalized', ...
    'Position',[0.02 0.90 0.96 0.06],'BackgroundColor','w', ...
    'ForegroundColor','k','FontSize',12,'FontWeight','bold', ...
    'HorizontalAlignment','left','String','Level 0 | Score 0 | Strikes 0/3');

% second line: messages to the player
S.msg = uicontrol(S.fig,'Style','text','Units','normalized', ...
    'Position',[0.02 0.84 0.96 0.06],'BackgroundColor','w', ...
    'ForegroundColor','k','FontSize',12, ...
    'HorizontalAlignment','left','String','Press Start');

% the 5 by 8 grid of squares (squareClick runs when one is clicked)
S.buttons = createGrid(S.fig,@squareClick);

% start / restart button
uicontrol(S.fig,'Style','pushbutton','String','Start','Units','normalized', ...
    'Position',[0.02 0.02 0.12 0.08],'FontSize',12,'FontWeight','bold', ...
    'Callback',@startGame);

% save S into the window so the callbacks can use it
guidata(S.fig,S);
end

% ==================================================================
% GAME FLOW
% ==================================================================

function startGame(src,~)
% runs when Start is pressed: resets everything and starts level 1
fig = ancestor(src,'figure');
S = guidata(fig);
stopTimer(S);         % cancel the timer from an old game
S.level = 0;
S.numCount = 4;
S.strikes = 0;
S.score = 0;
S = startLevel(S);
guidata(fig,S);
end

function S = startLevel(S)
% sets up a new level: puts the numbers on random squares and shows them
S.level = S.level + 1;
S.nextNumber = 1;
S.numberGrid = zeros(5,8);

% pick random squares and put 1, 2, 3 ... on them
picks = randomize(40, S.numCount);
for i = 1:S.numCount
    S.numberGrid(picks(i)) = i;
end

S.state = 'memorize';
S.msg.String = 'Memorize the numbers (click 1 to start early)';
drawGrid(S,true);     % true = show all the numbers
updateStatus(S);

% start a timer that hides the numbers after memTime seconds
stopTimer(S);
lvl = S.level;        % remember the level so an old timer can't hide a new level
fig = S.fig;
S.timer = timer('StartDelay',S.memTime,'TimerFcn',@(~,~) timeUp(fig,lvl));
start(S.timer);
end

function timeUp(fig,lvl)
% runs when the memorize timer finishes: hides the numbers
if ~ishandle(fig), return, end    % window was closed
S = guidata(fig);
% only hide if we are still memorizing the same level
if strcmp(S.state,'memorize') && S.level == lvl
    S.state = 'recall';
    S.msg.String = 'Click the squares in order';
    drawGrid(S,false);            % false = hide the numbers not clicked yet
    guidata(fig,S);
end
end

function squareClick(src,~,r,c)
% runs when a square at row r, column c is clicked
fig = ancestor(src,'figure');
S = guidata(fig);

% ignore clicks when the player isn't supposed to be clicking
if ~any(strcmp(S.state,{'memorize','recall'})), return, end

% ignore empty squares and squares that were already clicked
num = S.numberGrid(r,c);
if num == 0 || num < S.nextNumber, return, end

if num == S.nextNumber
    % ---- right square ----
    S.nextNumber = S.nextNumber + 1;
    S.state = 'recall';           % clicking 1 hides the rest early
    S.msg.String = 'Click the squares in order';
    drawGrid(S,false);
    if S.nextNumber > S.numCount
        % all numbers clicked: level done, 10 points per number
        S.score = S.score + 10*S.numCount;
        S.msg.String = 'Correct!';
        if S.numCount == 40
            % the whole grid was full so the player wins
            S.state = 'over';
            S.msg.String = sprintf('You won! Final score %d',S.score);
        else
            S.numCount = S.numCount + 1;   % one more number next level
            S = nextLevel(S);
        end
    end
else
    % ---- wrong square: add a strike and show the answers ----
    S.strikes = S.strikes + 1;
    drawGrid(S,true);
    if S.strikes >= S.maxStrikes
        S.state = 'over';
        S.msg.String = sprintf('Game over. Final score %d',S.score);
    else
        S.msg.String = sprintf('Wrong! Next was %d',S.nextNumber);
        S = nextLevel(S);         % same number of squares next level
    end
end
updateStatus(S);
guidata(fig,S);
end

function S = nextLevel(S)
% waits a moment so the player can see what happened, then starts the next level
S.state = 'between';              % clicks are ignored during the wait
updateStatus(S);
guidata(S.fig,S);
pause(1.5);
if ~ishandle(S.fig), return, end  % window was closed during the wait
cur = guidata(S.fig);
if ~strcmp(cur.state,'between') || cur.level ~= S.level
    S = cur;        % Start was pressed during the wait, so don't start another level
    return
end
S = startLevel(cur);
end

% ==================================================================
% DISPLAY
% ==================================================================

function drawGrid(S,showAll)
% draws every square
%   empty square           -> white, blank
%   number showing         -> white, big black number
%   hidden number          -> solid black
%   already clicked number -> grey, black number
for r = 1:5
    for c = 1:8
        num = S.numberGrid(r,c);
        if num == 0
            txt = '';
            back = [1 1 1];
        elseif num < S.nextNumber
            txt = num2str(num);
            back = [0.75 0.75 0.75];
        elseif showAll
            txt = num2str(num);
            back = [1 1 1];
        else
            txt = '';
            back = [0 0 0];
        end
        set(S.buttons(r,c),'String',txt,'BackgroundColor',back);
    end
end
end

function updateStatus(S)
% updates the level / score / strikes line at the top
S.status.String = sprintf('Level %d | Score %d | Strikes %d/%d', ...
    S.level,S.score,S.strikes,S.maxStrikes);
end

% ==================================================================
% CLEAN UP
% ==================================================================

function stopTimer(S)
% stops and deletes the memorize timer if there is one
if ~isempty(S.timer) && isvalid(S.timer)
    stop(S.timer);
    delete(S.timer);
end
end

function closeGame(fig,~)
% runs when the window is closed: delete the timer first so it can't
% try to use a window that no longer exists
S = guidata(fig);
if ~isempty(S), stopTimer(S); end
delete(fig);
end
