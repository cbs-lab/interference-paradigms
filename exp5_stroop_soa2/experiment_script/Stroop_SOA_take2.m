% Stroop experiment with manipulation of SOA
% panis 13 september 2025

% 50 blocks of 48 trials  = 2400 trials x max 2s = max 80 minutes

% SOAs : take 2: 0 33 66 100     old :0, 50, 100, 200

% target presented until response!


clear all;

try

% Clear the workspace
close all;
clear;
sca;

% Setup PTB with some default values
PsychDefaultSetup(2);

% Seed the random number generator
rng('shuffle')

% paths and vars
addpath('~/Documents/Experiments/exfunc/');      % path to the library with aux functions
expath = '~/Documents/Experiments/Stroop_soa_take2/';  % path to your program
%tid_xfile=[expath 'dataStroop_SOA_test.dat'];    % data file

%iv_list='word color '; 
%tv_list='pid gen age hand glasses ss bl tr practice rd fixationduration blankduration targetduration ';  
%dv_list='corresp resp respac resperr rt outlier';
%save_list=[tv_list iv_list dv_list];            

% trial inserts:
% systematic permutations of all combinations of independent variables
% if some combinations occur more often others or not at all, code it here
% can exceed the number of blocks per trial, but #inserts/#blocks must be
% an integral number!
% columns correspond to first entries in IV list: 

% column 1: word (1=GREEN,2=RED, 3=XXXX)
% column 2: color (1=green, 2=red)
% column 3: SOA (1= 0 ms,  2=  33 ms,  3 = 67 ms, 4 = 100 ms)

% 24 trial types

t_inserts=[...
    1 1 1;
    1 2 1;
    2 1 1;
    2 2 1;
    3 1 1;
    3 2 1;

    1 1 2;
    1 2 2;
    2 1 2;
    2 2 2;
    3 1 2;
    3 2 2;

    1 1 3;
    1 2 3;
    2 1 3;
    2 2 3;
    3 1 3;
    3 2 3;

    1 1 4;
    1 2 4;
    2 1 4;
    2 2 4;
    3 1 4;
    3 2 4;

    1 1 1;
    1 2 1;
    2 1 1;
    2 2 1;
    3 1 1;
    3 2 1;

    1 1 2;
    1 2 2;
    2 1 2;
    2 2 2;
    3 1 2;
    3 2 2;

    1 1 3;
    1 2 3;
    2 1 3;
    2 2 3;
    3 1 3;
    3 2 3;

    1 1 4;
    1 2 4;
    2 1 4;
    2 2 4;
    3 1 4;
    3 2 4];
    
    
%% block inserts
b_inserts=[1; 0;0;0;0;0;0;0;0;0;0;...   %10
              0;0;0;0;0;0;0;0;0;0;...   %20
              0;0;0;0;0;0;0;0;0;0;...   %30
              0;0;0;0;0;0;0;0;0;0;...   %40
              0;0;0;0;0;0;0;0;0;0];     %50 blocks

   
%tpb=trials_per_block
tpb = 48; 

%choose so that there is a natural number of repetitions per session:
%#inserts/#blocks must be an integral number!
%rest is done by the program: it counts the number of trials inserts and block inserts, 
%then creates a sequence where every condition 
%occurs once in a string of consecutive blocks and there are enough such strings to fill out the sequence. 


% stimulus specifications

%durations are in frame units (check monitor specs)
fix_dur       = 24;  % 334 ms

SOA2_dur      = 2; % 33 ms black word  NEW SOAs...
SOA3_dur      = 4; % 66 ms
SOA4_dur      = 6; % 100 ms

blank_dur_SOA1 = 27; % 450 ms
blank_dur_SOA2 = 25; % 417 ms
blank_dur_SOA3 = 23; % 384 ms
blank_dur_SOA4 = 21; % 350 ms


safety = 0.003; %this safety margin makes sure that the monitor can flip in time

maxWait=1.2; % NEW DEADLINE of 1200 ms


escapeKey = KbName('ESCAPE');

%sizes are in pixel
wordsize = 36;

% colors
screen_color = [128 128 128];                 
fix_color  = [0 0 0];         
txt_color = [0 0 0];

col_green = [0 128 0];
col_red = [128 0 0];

var_declarations1;            


%% questions
pid      = input('Subject:          ');
ss       = input('Session:          ');
rd       = input('Randomisierung:   ');  % use sum of subject and session; 666='no permutation'
gen      = input('Gender:           ');  % 1=female   2=male (always alphabetically ordered)
age      = input('Age:              ');
hand     = input('Handedness:       '); % left=1   right=2
glasses  = input('Corrected vision? '); % no=1  yes=2

% screen_settings



% Set the screen number to the external secondary monitor if there is one
% connected
screenNumber = max(Screen('Screens'));

% Define black, white and grey
white = WhiteIndex(screenNumber);
grey = white / 2;
black = BlackIndex(screenNumber);

Screen('Preference','SkipSyncTests',2); 
Screen('Preference', 'Verbosity', 0);


% Open the screen
[window, windowRect] = PsychImaging('OpenWindow', screenNumber, grey, [], 32, 2);
Screen('Preference','SkipSyncTests',2); 


% remove cursor (after OpenWindow)
HideCursor;

%disabling keyboard input to Matlab
ListenChar(2);

% Set maximum priority level
topPriorityLevel = MaxPriority(window);
Priority(topPriorityLevel);

% Query the frame duration
framedur = Screen('GetFlipInterval', window); % 0.0167 

% Get the centre coordinate of the window
[xCenter, yCenter] = RectCenter(windowRect);

% Set the blend funciton for the screen
Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA');

Screen('FillRect', window, screen_color);
Screen('TextColor', window, txt_color); 
Screen('TextSize', window, wordsize);
Screen('TextFont', window, 'Arial');
% Flip to clear
Screen('Flip', window);

% init
randomize_t_inserts;    %randomizes the trials

% set back a few counters for the next block
cum_rt_bl=0;        % correct RT
freq_error_bl=0;    %number of errors
freq_outliers_bl=0; %number of no responses    

% instruction screen
Screen('FillRect', window,screen_color);

DrawFormattedText(window, ['Hallo! \n\n Welcome to this Stroop experiment. \n\n\n\n' ...
    'In each trial you will see a string of letters that at some point will be colored either in green or red. \n\n' ...
    'Your task is to ignore the letters and to respond as fast and accurate as possible to the color of the letters. \n\n' ...
    'Please respond to color green by pressing the left button with your left index finger; \n\n' ...
    'respond to color red by pressing the right button with your right index finger. \n\n' ...
    'Always keep your fingers on the buttons during a block of trials. \n\n' ...
    'There is a response deadline of 1200 ms. \n\n\n\n' ...
    'Press any button to start with a practice block, followed by 50 experimental blocks. \n\n' ...
    'You can take a short break between the blocks. Success!'],...
            'center', 'center', [0 0 0]);

Screen('Flip',window); 
%KbWait([], 2);

KbStrokeWait;


Screen('Flip',window); 

% main sequence ------------------------------------------------------
for bl=1:(bps+pbps)
    
    % block-independent variables (all the IVs that are varied in blocks)

    practice = b_inserts(bl,1); % 1=practice
    %...

    % create data matrix to save data for each for each block
    respMat = NaN([tpb, 20]); % save 20 numbers for each trial per block (per session)

    %RTBox('clear')
    
   % Screen('TextColor', window, [255 0 0]);
    if practice == 1
    text_block_message=['Block ' num2str(bl) ' of ' num2str(bps+pbps) '\n Practice block. \n\n' ...
        'Press a button to continue...'];
    else
    text_block_message=['Block ' num2str(bl) ' of ' num2str(bps+pbps) '\n\n' ...
        'Press a button to continue...'];
    end
    Screen('FillRect', window,screen_color);
    DrawFormattedText(window, text_block_message, 'center','center',[0 0 0]);


    Screen('Flip',window); 

    KbStrokeWait;
    
    Screen('Flip',window); % turn off block number
    
  %----------------------------------trial sequence --------------  
    for tr=1:tpb % trials per block
       
        %%init
        resp    =0; 
        respac  =0; 
        resperr =0; 
        rt      =0; 
        outlier =0;
        
        % trial-independent variables (all the IVs varied in trials, columns of the trial insert matrix)
        word    = condlist(tr+(bl-1)*tpb,1);
        color   = condlist(tr+(bl-1)*tpb,2);    
        corresp = condlist(tr+(bl-1)*tpb,2); 
        SOA     = condlist(tr+(bl-1)*tpb,3); 


        % run! run! run!        %this is the section with the delicate timing!
       
        % Principle for the following: Draw a picture named 'w', "flip" it to the screen, and note the time.
        % SYNTAX: actual onset time of picture w's = Screen('Flip', w, desired time)

        % fixation point only
            Screen('FillRect', window, screen_color);
            Screen('FillOval', window, fix_color, [xCenter-3, yCenter-3, xCenter+3, yCenter+3]);        
            fix_onset = Screen('Flip',window);
    
        % blank
            Screen('FillRect', window, screen_color);                      
            blank_onset = Screen('Flip',window,fix_onset+(fix_dur*framedur)-safety);
    
        % word in black or stroop stimulus...    
        if SOA == 1 % classic Stroop

            % target
            Screen('FillRect', window, screen_color);                    
            if word == 1 % GREEN
                  if color == 1 % green
                     DrawFormattedText(window, 'GREEN', 'center', 'center', [0 128 0]);
                  else  % red
                      DrawFormattedText(window, 'GREEN', 'center', 'center', [128 0 0]);    
                  end
            elseif word == 2 % word RED
                     if color == 1 % green
                       DrawFormattedText(window, 'RED', 'center', 'center', [0 128 0]);
                     else % red
                       DrawFormattedText(window, 'RED', 'center', 'center', [128 0 0]);
                     end
            elseif word == 3 % word XXXX
                     if color == 1 % green
                       DrawFormattedText(window, 'XXXX', 'center', 'center', [0 128 0]);
                     else % red
                       DrawFormattedText(window, 'XXXX', 'center', 'center', [128 0 0]);
                     end

            end
           target_onset=Screen('Flip',window,blank_onset+(blank_dur_SOA1*framedur)-safety);
            initTime = GetSecs; 

        elseif SOA == 2 % 33 ms

            % word in black
            Screen('FillRect', window, screen_color);  
            if word == 1 % GREEN     
                DrawFormattedText(window, 'GREEN', 'center', 'center', [0 0 0]);      
            elseif word == 2 % word RED   
                DrawFormattedText(window, 'RED', 'center', 'center', [0 0 0]);   
            elseif word == 3 % word XXXX   
                DrawFormattedText(window, 'XXXX', 'center', 'center', [0 0 0]);     
            end
         word_onset = Screen('Flip',window,blank_onset+(blank_dur_SOA2*framedur)-safety);

            % target
            Screen('FillRect', window, screen_color);           
            if word == 1 % GREEN
                  if color == 1 % green
                     DrawFormattedText(window, 'GREEN', 'center', 'center', [0 128 0]);
                  else  % red
                      DrawFormattedText(window, 'GREEN', 'center', 'center', [128 0 0]);    
                  end
            elseif word == 2 % word RED
                     if color == 1 % green
                       DrawFormattedText(window, 'RED', 'center', 'center', [0 128 0]);
                     else % red
                       DrawFormattedText(window, 'RED', 'center', 'center', [128 0 0]);
                     end
            elseif word == 3 % word XXXX
                     if color == 1 % green
                       DrawFormattedText(window, 'XXXX', 'center', 'center', [0 128 0]);
                     else % red
                       DrawFormattedText(window, 'XXXX', 'center', 'center', [128 0 0]);
                     end
            end
         target_onset=Screen('Flip',window,word_onset+(SOA2_dur*framedur)-safety);
            initTime = GetSecs; 

        elseif SOA == 3 % 66 ms

            % word in black
            Screen('FillRect', window, screen_color);  
            if word == 1 % GREEN     
                DrawFormattedText(window, 'GREEN', 'center', 'center', [0 0 0]);      
            elseif word == 2 % word RED   
                DrawFormattedText(window, 'RED', 'center', 'center', [0 0 0]);  
            elseif word == 3 % word XXXX   
                DrawFormattedText(window, 'XXXX', 'center', 'center', [0 0 0]);  
            end
         word_onset = Screen('Flip',window,blank_onset+(blank_dur_SOA3*framedur)-safety);

            % target
            Screen('FillRect', window, screen_color);           
            if word == 1 % GREEN
                  if color == 1 % green
                     DrawFormattedText(window, 'GREEN', 'center', 'center', [0 128 0]);
                  else  % red
                      DrawFormattedText(window, 'GREEN', 'center', 'center', [128 0 0]);    
                  end
            elseif word == 2 % word RED
                     if color == 1 % green
                       DrawFormattedText(window, 'RED', 'center', 'center', [0 128 0]);
                     else % red
                       DrawFormattedText(window, 'RED', 'center', 'center', [128 0 0]);
                     end
            elseif word == 3 % word XXXX
                     if color == 1 % green
                       DrawFormattedText(window, 'XXXX', 'center', 'center', [0 128 0]);
                     else % red
                       DrawFormattedText(window, 'XXXX', 'center', 'center', [128 0 0]);
                     end
            end
         target_onset=Screen('Flip',window,word_onset+(SOA3_dur*framedur)-safety);
            initTime = GetSecs; 

       elseif SOA == 4 % 100 ms

            % word in black
            Screen('FillRect', window, screen_color);  
            if word == 1 % GREEN     
                DrawFormattedText(window, 'GREEN', 'center', 'center', [0 0 0]);      
            elseif word == 2 % word RED   
                DrawFormattedText(window, 'RED', 'center', 'center', [0 0 0]);   
            elseif word == 3 % word XXXX   
                DrawFormattedText(window, 'XXXX', 'center', 'center', [0 0 0]);  
            end
         word_onset = Screen('Flip',window,blank_onset+(blank_dur_SOA4*framedur)-safety);

            % target
            Screen('FillRect', window, screen_color);           
            if word == 1 % GREEN
                  if color == 1 % green
                     DrawFormattedText(window, 'GREEN', 'center', 'center', [0 128 0]);
                  else  % red
                      DrawFormattedText(window, 'GREEN', 'center', 'center', [128 0 0]);    
                  end
            elseif word == 2 % word RED
                     if color == 1 % green
                       DrawFormattedText(window, 'RED', 'center', 'center', [0 128 0]);
                     else % red
                       DrawFormattedText(window, 'RED', 'center', 'center', [128 0 0]);
                     end
            elseif word == 3 % word XXXX
                     if color == 1 % green
                       DrawFormattedText(window, 'XXXX', 'center', 'center', [0 128 0]);
                     else % red
                       DrawFormattedText(window, 'XXXX', 'center', 'center', [128 0 0]);
                     end
            end
         target_onset=Screen('Flip',window,word_onset+(SOA4_dur*framedur)-safety);
            initTime = GetSecs; 

        end

        % final blank: REMOVED TO PRESENT TARGET UNTIL RESPONSE
     %   Screen('FillRect', window, screen_color);     
     %   blank2_onset = Screen('Flip',window,target_onset+(target_dur*framedur)-safety );
           
  
        % collect response: left button, right button, or escape
        
        keyisdown=0; 
        %while (keyisdown == 0 && (GetSecs-initTime)<maxWait)
        while (keyisdown == 0)
         
        %[keyisdown, secs, keycode] = KbCheck;            
            %keyisdown = RTBox('EventsAvailable');   
            [~, secs, KeyCode, deltaSecs] = KbCheck;
            if KeyCode(escapeKey)
              ShowCursor;
              ListenChar(0); 
              sca;
              return
            elseif KeyCode(11)==1 | KeyCode(14)==1 
                keyisdown = 1;
            end
            
            if GetSecs-initTime > maxWait
                keyisdown = 2;
            end

        end

        Screen('FillRect', window, screen_color);     
        blank2_onset = Screen('Flip',window); %,target_onset+(target_dur*framedur)-safety );
     
        % Read out response event,  response time,  or no-response
      
        if keyisdown == 1 % response given
            
            %[t, RespEvent]  =  RTBox(1)  ;     
            rt = (secs - target_onset) ; % RT in s

            if KeyCode(11)==1 
                resp = 1; % left button
            elseif KeyCode(14)==1 
                resp = 2; % right button
         
            end


            if resp==corresp %correct response = 1 for green, 2 for red
                    
                respac=1;
                cum_rt_bl=cum_rt_bl+rt; 
                corr_feedback; 

            else
                freq_error_bl=freq_error_bl+1;   
                respac = 0;
                error_feedback;  
            end
                           
        else % no response detected during maxWait
            
            freq_error_bl=freq_error_bl+1;   
            rt = 10;
            resp = 0;
            respac = 10;
            speed_feedback;
           
        end

  

       fixationduration = blank_onset - fix_onset;
               
       if SOA == 1
            blankduration = target_onset - blank_onset;
            wordduration = 0;
       else
            blankduration = word_onset - blank_onset;
            wordduration = target_onset - word_onset;
       end

       targetduration = blank2_onset - target_onset;

       
        % Record the trial data into data matrix

        row = tr; 
        respMat(row, 1) = pid;
        respMat(row, 2) = ss;
        respMat(row, 3) = rd;
        respMat(row, 4) = gen;
        respMat(row, 5) = age;
        respMat(row, 6) = hand;
        respMat(row, 7) = glasses;   
        respMat(row, 8) = practice;
        respMat(row, 9) = bl;
        respMat(row, 10) = tr;
        respMat(row, 11) = word;
        respMat(row, 12) = color;
        respMat(row, 13) = SOA;
        respMat(row, 14) = fixationduration;
        respMat(row, 15) = blankduration;
        respMat(row, 16) = wordduration;
        respMat(row, 17) = targetduration;
        respMat(row, 18) = rt * 1000; % RT in ms
        respMat(row, 19) = resp;
        respMat(row, 20) = respac;

    end %trial loop

    feedback_setting=[1,1,1]; 
    %block feedback
    txt2=['Correct responses: ', num2str(100*(tpb-freq_error_bl-freq_outliers_bl)/tpb), ' %'];
    txt3=['Errors: ', num2str(freq_error_bl)];
    txt4=['Mean RT: ', num2str(round(1000*cum_rt_bl/(tpb-freq_error_bl-freq_outliers_bl))), ' ms'];
    Screen('TextColor', window, [255 0 0]);
    Screen('DrawText', window, 'Last block:',xCenter-100,yCenter-90);
    Screen('TextColor', window, txt_color);

    if feedback_setting(1,1)==1 
        Screen('DrawText', window, txt2,xCenter-100,yCenter-30); 
    end
    if feedback_setting(1,2)==1 
        Screen('DrawText', window, txt3,xCenter-100,yCenter+0); 
    end
    if feedback_setting(1,3)==1 
        Screen('DrawText', window, txt4,xCenter-100,yCenter+30); 
    end

    Screen('TextColor', window, [255 0 0]);
    Screen('DrawText', window, 'Press a button to continue...',xCenter-100,yCenter+90);
    Screen('TextColor', window, txt_color);
    Screen('Flip',window); 

    KbStrokeWait;
    Screen('Flip',window); 

    %set back a few counters for the next block
    cum_rt_bl=0; freq_error_bl=0; freq_outliers_bl=0; 


    % save data at end of each block
    filename = ['WP2_1_data_Stroop_SOA_take2_subj' num2str(pid) '_session' num2str(ss) '_block' num2str(bl)];

    savefile = ['~/Documents/Experiments/Stroop_soa_take2/' filename '.mat'];

    save(savefile, 'respMat');


end %block loop

% script say_bye2
Screen('TextColor', window, [255 0 0]);
text_bye='You are ready! Thanks a lot for your participation!';
textsize_bye=Screen('TextBounds',window,text_bye);
Screen('DrawText', window, text_bye,xCenter-textsize_bye(3)/2,yCenter-textsize_bye(4)/2);
Screen('TextColor', window, [0 0 0]);
Screen('Flip',window); 
%KbWait([], 2);
KbStrokeWait;

Screen('Flip',window); % turn off 

% enable transmission of keypresses to matlab
ListenChar(0); 

ShowCursor;

% exit
fclose('all'); Screen('CloseAll'); clear all; %RTBox('close');

%the try..catch structure around the program nicely prevents that MATLAB hangs when the program crashes
catch 
    fclose('all'); Screen('CloseAll'); clear all; ListenChar(0); ShowCursor;
    crash_str='ESCAPE/CRASH'; crash_str
end