% stop-signal experiment 

% panis 17 oktober 2025

% 50 blocks of 40 trials  = 2000 trials x 2s = 67 minutes without breaks = 200 trials per
% stop-signal condition, and 1200 go-only trials 

% stop-signal 40 % of trials with go-stop SOA of 100 (6 frames), 133 (8
% frames), 167 (10 frames) or 200 ms (12 frames)

% target or go signal (2 frames) 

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
expath = '~/Documents/Experiments/stopsignal/';  % path to your program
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

% column 1: go arrow direction (1=left,2=right)
% column 2: stopsignal (1=present, 2=absent)
% column 3: SOA (1= 117 ms,  2=  150 ms,  3 = 183 ms, 4 = 217, 5= inf ms or no stop-signal)

% 20 trial types

t_inserts=[...
    1 1 1;
    1 1 1;
    1 2 1;
    1 2 1;
    1 2 1;

    1 1 2;
    1 1 2;
    1 2 2;
    1 2 2;
    1 2 2;

    1 1 3;
    1 1 3;
    1 2 3;
    1 2 3;
    1 2 3;

    1 1 4;
    1 1 4;
    1 2 4;
    1 2 4;
    1 2 4;

    2 1 1;
    2 1 1;
    2 2 1;
    2 2 1;
    2 2 1;

    2 1 2;
    2 1 2;
    2 2 2;
    2 2 2;
    2 2 2;

    2 1 3;
    2 1 3;
    2 2 3;
    2 2 3;
    2 2 3;

    2 1 4;
    2 1 4;
    2 2 4;
    2 2 4;
    2 2 4];
    
%% block inserts
b_inserts=[1;1;0;0;0;0;0;0;0;0;0;0;...   %10
               0;0;0;0;0;0;0;0;0;0;...   %20
               0;0;0;0;0;0;0;0;0;0;...   %30
               0;0;0;0;0;0;0;0;0;0;...   %40
               0;0;0;0;0;0;0;0;0;0];     %52 blocks of which 50 experimental

%tpb=trials_per_block
tpb = 40; % 2 arrow directions x 4 delays x 5 trials (2 with x 3 without stop)

%choose so that there is a natural number of repetitions per session:
%#inserts/#blocks must be an integral number!
%rest is done by the program: it counts the number of trials inserts and block inserts, 
%then creates a sequence where every condition 
%occurs once in a string of consecutive blocks and there are enough such strings to fill out the sequence. 


% stimulus specifications

%durations are in frame units (check monitor specs)
fix_dur       = 30; % 500 ms
blank_dur     = 30; % 500 ms
go_dur = 2; % 33 ms
c1_dur = 4; % 67 ms -> if 4 then smallest SOA =100 ms ...83 ms  -> if 5 then smallest SOA = 117 ms 
c2_dur = 2;
c3_dur = 2;
c4_dur = 2; % 33 ms
c5_dur = 2;
c6_dur = 2;
c7_dur = 2; % total so far: 300 ms

bl2_dur = 18; % 300 ms -> deadline = 600 ms  / 23 frames = 383 ms = 700 ms deadline...

safety = 0.003; %this safety margin makes sure that the monitor can flip in time

%maxWait=.6; % .7 second

box_size = 40;

wordsize = 36;

Asize   = 10;
LineThickness = 8;
CueSize = 15;


escapeKey = KbName('ESCAPE');

% colors
screen_color = [155 155 155]; % grey        
fix_color  = [0 0 0]; % black
box_color  = [0 0 0]; % black
stop_color  = [200 0 0]; % red

cue_color  = [0 0 0]; % black
txt_color  = [0 0 0]; % black

% Here we set the size of the arms of our arrows
arrowDimPix = 10;

% Now we set the coordinates (these are all relative to zero we will let
% the drawing routine center the arrow at the correct location...)
rightxCoords = [0 -arrowDimPix 0 -arrowDimPix ];
rightyCoords = [0 arrowDimPix 0 -arrowDimPix ];
rightallCoords = [rightxCoords; rightyCoords];

leftxCoords = [0 arrowDimPix 0 arrowDimPix];
leftyCoords = [0 -arrowDimPix 0 arrowDimPix];
leftallCoords = [leftxCoords; leftyCoords];

% Set the line width for our arrow
lineWidthPix = 3;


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
[window, windowRect] = PsychImaging('OpenWindow', screenNumber, black, [], 32, 2);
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

% set back a few counters for the first block
cum_rt_bl=0;        % correct RT
freq_error_bl=0;    %number of errors
freq_outliers_bl=0; %number of no responses without stopsignal  (too slow) 
freq_succes_stop_bl=0; % number of no responses with stop (succesful stop)

  
% instruction screen
Screen('FillRect', window,screen_color);

DrawFormattedText(window, ['Hallo! \n\n Welcome to this stop-signal experiment. \n\n\n\n' ...
    'In each trial you will see an arrow pointing left or right and perhaps a red square outline. \n\n' ...
    'Your task is to respond as accurate and as fast as possible to the arrow direction, \n\n' ...
    'and to try to withhold or suppress your response when the red square outline is presented. \n\n' ...
    'Please respond to a left-pointing arrow by pressing the left button with your left index finger; \n\n' ...
    'respond to a right-pointing arrow by pressing the right button with your right index finger. \n\n' ...
    'Always keep your fingers on the buttons during a block of trials. \n\n' ...
    'There is a response deadline of 600 ms - try to avoid the "too slow" message. \n\n\n\n' ...
    'Press any button to start with the first of two practice blocks, followed by 50 experimental blocks. \n\n' ...
    'You can take a short break between the blocks. Success!'],...
            'center', 'center', txt_color);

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
    respMat = NaN([tpb, 33]); % save 27 numbers for each trial per block (per session)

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
    DrawFormattedText(window, text_block_message, 'center','center',txt_color);

    Screen('Flip',window); 

    % allow to QUIT when pressing ESC during screen with info block number
    %[secs, keyCode, deltaSecs] = KbStrokeWait;
    %if KeyCode(escapeKey)
    %           ShowCursor;
    %           ListenChar(0); 
    %           sca;
    %           return
    %end

    KbStrokeWait;

    Screen('Flip',window); % turn off block number

    % Create queue for millikeys
       % create a queue to collect button presses from LabHackers
        % Millikeys - device 12 or 15   - use 

    [id,name] = GetKeyboardIndices;
    deviceID = id(9);
    KbQueueCreate(deviceID);
    KbQueueStart(deviceID);

  %----------------------------------trial sequence --------------  
    for tr=1:tpb % trials per block
       
        %%init
        resp    =0; 
        respac  =0; 
        %resperr =0; 
        rt      =0; 
        %outlier =0;
        
        % trial-independent variables (all the IVs varied in trials, columns of the trial insert matrix)
        go_dir        = condlist(tr+(bl-1)*tpb,1);
        stop_signal   = condlist(tr+(bl-1)*tpb,2);    % 1 = yes, 2 = no
        corresp       = condlist(tr+(bl-1)*tpb,1); 
        SSD           = condlist(tr+(bl-1)*tpb,3);    % 1 = 100, 2 = 133, 3 = 166, 4 = 200, 5 = infinite SOA

        KbQueueFlush(deviceID);

        % run! run! run!        %this is the section with the delicate timing!
       
        % Principle for the following: Draw a picture named 'w', "flip" it to the screen, and note the time.
        % SYNTAX: actual onset time of picture w's = Screen('Flip', w, desired time)



        % fixation point only
        Screen('FillRect', window, screen_color);
        Screen('FillOval', window, fix_color, [xCenter-3, yCenter-3, xCenter+3, yCenter+3]);   
        fix_onset = Screen('Flip',window);
    
   

        % blank
        Screen('FillRect', window, screen_color);
        blank_onset = Screen('Flip',window, fix_onset+(fix_dur*framedur)-safety); % end fix
    
        % go onset
        Screen('FillRect', window, screen_color);
       a=10;
       b=10;
        xrand = (a+b)*rand(1,1) -a;

        yrand = (a+b)*rand(1,1) -a;

        if go_dir == 1 % left-pointing target
            % Draw 1 ARROW in white, set it to the correct positions and
            % set good quality antialiasing
            Screen('DrawLines', window, leftallCoords,...
                lineWidthPix, cue_color, [xCenter-(arrowDimPix/2)+xrand yCenter+yrand], 2); 
        elseif go_dir == 2 % RIGHT pointing target 
                Screen('DrawLines', window, rightallCoords,...
                lineWidthPix, cue_color, [xCenter+(arrowDimPix/2)+xrand yCenter+yrand], 2);
        end


      %  if go_dir == 1 % left arrow
      %      Screen('DrawLine', window, cue_color, xCenter-Asize+xrand, yCenter+yrand, xCenter+Asize+xrand, yCenter-Asize+yrand,5);
      %      Screen('DrawLine', window, cue_color, xCenter-Asize+xrand, yCenter+yrand, xCenter+Asize+xrand, yCenter+Asize+yrand,5);
      %  elseif go_dir == 4
      %      Screen('DrawLine', window, cue_color, xCenter+Asize+xrand, yCenter+yrand, xCenter-Asize+xrand, yCenter-Asize+yrand,5);
      %      Screen('DrawLine', window, cue_color, xCenter+Asize+xrand, yCenter+yrand, xCenter-Asize+xrand, yCenter+Asize+yrand,5);
      %  end
        go_onset = Screen('Flip',window, blank_onset+(blank_dur*framedur)-safety); % end blank
        initTime = GetSecs; 



        % C1 screen
        Screen('FillRect', window, screen_color);
        c1_onset = Screen('Flip',window, go_onset+(go_dur*framedur)-safety); % end go


        % C2 screen
        Screen('FillRect', window, screen_color);
        if SSD == 1  % 100 ms SOA
            if bl>1
            if stop_signal == 1 % present stop
                Screen('FrameRect', window, stop_color, [xCenter-box_size, yCenter-box_size, xCenter+box_size, yCenter+box_size],5);
            end
            end
        end
        c2_onset = Screen('Flip',window, c1_onset+(c1_dur*framedur)-safety); % end C1

        % C3 screen
        Screen('FillRect', window, screen_color);
        if SSD == 1 | SSD == 2 % 100 or 133 ms SOA
            if bl>1
            if stop_signal == 1 % present stop
                 Screen('FrameRect', window, stop_color, [xCenter-box_size, yCenter-box_size, xCenter+box_size, yCenter+box_size],5);
            end
            end
        end
        c3_onset = Screen('Flip',window, c2_onset+(c2_dur*framedur)-safety); % end C2

        % C4 screen
        Screen('FillRect', window, screen_color);
        if SSD == 1 | SSD == 2 | SSD == 3 % 100 or 133 or 166 ms SOA
            if bl>1
            if stop_signal == 1 % present stop
                Screen('FrameRect', window, stop_color, [xCenter-box_size, yCenter-box_size, xCenter+box_size, yCenter+box_size],5);
            end
            end
        end
        c4_onset = Screen('Flip',window, c3_onset+(c3_dur*framedur)-safety); % end C3

         % C5 screen
        Screen('FillRect', window, screen_color);
        if SSD == 2 | SSD == 3 | SSD == 4 % 100 or 133 or 166 ms SOA
            if bl>1
            if stop_signal == 1 % present stop
               Screen('FrameRect', window, stop_color, [xCenter-box_size, yCenter-box_size, xCenter+box_size, yCenter+box_size],5);
            end
            end
        end
        c5_onset = Screen('Flip',window, c4_onset+(c4_dur*framedur)-safety); % end C4

         % C6 screen
        Screen('FillRect', window, screen_color);
        if SSD == 3 | SSD == 4 % 100 or 133 or 166 ms SOA
            if bl>1
            if stop_signal == 1 % present stop
                Screen('FrameRect', window, stop_color, [xCenter-box_size, yCenter-box_size, xCenter+box_size, yCenter+box_size],5);
            end
            end
        end
        c6_onset = Screen('Flip',window, c5_onset+(c5_dur*framedur)-safety); % end C5

         % C7 screen
        Screen('FillRect', window, screen_color);
        if SSD == 4 % 100 or 133 or 166 ms SOA
            if bl>1
            if stop_signal == 1 % present stop
                Screen('FrameRect', window, stop_color, [xCenter-box_size, yCenter-box_size, xCenter+box_size, yCenter+box_size],5);
            end
            end
        end
        c7_onset = Screen('Flip',window, c6_onset+(c6_dur*framedur)-safety); % end C6




        % blank2
        Screen('FillRect', window, screen_color);       
     
        bl2_onset = Screen('Flip',window, c7_onset+(c7_dur*framedur)-safety); % end C7

        % final blank
        Screen('FillRect', window, screen_color);     
        final_onset = Screen('Flip',window,bl2_onset+(bl2_dur*framedur)-safety ); % end blank2 (800 ms since target onset)
   




% CHECK RESPONSES IN QUEUE
         [pressed, firstpress] = KbQueueCheck(deviceID);

       if pressed % responded

             % get RT and response button
             if firstpress(11) ~= 0 % left button
                 rt = firstpress(11) - go_onset; 
                 resp = 1;
             elseif firstpress(14) ~= 0 %right button
                 rt = firstpress(14) - go_onset;
                 resp = 2;
             end

            if stop_signal == 2 % go-trial: stop signal NOT presented 

                  if resp==corresp 
                     respac=1;
                     cum_rt_bl=cum_rt_bl+rt; 
                     if bl < 3
                          stop_corr_feedback;
                     end  
                     if bl > 2
                         stop_empty_feedback;
                     end

                  else % error response
                     respac=0;
                     freq_error_bl=freq_error_bl+1; 
                      if bl < 3
                          stop_error_feedback;
                      end
                      if bl > 2
                         stop_empty_feedback;
                      end
                  end


             elseif stop_signal == 1 % stop signal trial with response
                  if resp==corresp 
                     respac=1; 
                     cum_rt_bl=cum_rt_bl+rt; 
                     if bl==1
                        stop_corr_feedback;
                     end
                     if bl==2
                         stop_corr_failed_feedback;
                     end
                     if bl > 2
                         stop_empty_feedback;
                     end
                  else % error response
                     respac=0;
                     freq_error_bl=freq_error_bl+1; 
                     if bl==1
                         stop_error_feedback;
                     end
                     if bl==2
                         stop_error_failed_feedback;
                     end
                     if bl > 2
                         stop_empty_feedback;
                     end
                  end
             end

       else % no response

             rt = 10;
             resp = 0;
             if stop_signal == 2 % go trial
                    freq_outliers_bl=freq_outliers_bl+1;  
                    respac = 10;
                    stop_speed_feedback;
             elseif stop_signal == 1 
                    if bl == 1 % only go trials
                        freq_outliers_bl=freq_outliers_bl+1; 
                        stop_speed_feedback;
                        respac = 10;
                    end
                    if bl == 2 % stopsignal trial
                         freq_succes_stop_bl=freq_succes_stop_bl+1;  
                        stop_corr_feedback;
                        respac = 1;
                    end
                    if bl > 2 % stopsignal trial
                        freq_succes_stop_bl=freq_succes_stop_bl+1;  
                         stop_empty_feedback;
                          respac = 1;
                    end
             end
            
       
        end



       % calculate stimulus durations
       fixduration   = blank_onset - fix_onset;
       blankduration = go_onset - blank_onset;
       goduration    = c1_onset - go_onset;
       c1duration    = c2_onset - c1_onset;
       c2duration    = c3_onset - c2_onset;
       c3duration    = c4_onset - c3_onset;
       c4duration    = c5_onset - c4_onset;
       c5duration    = c6_onset - c5_onset;
       c6duration    = c7_onset - c6_onset;
       c7duration    = bl2_onset - c7_onset;
       blank2duration = final_onset - bl2_onset;
       soa100 = c2_onset - go_onset;
       soa133 = c3_onset - go_onset;
       soa167 = c4_onset - go_onset;
       soa200 = c5_onset - go_onset;
       deadline = final_onset - go_onset;
       trialduration = final_onset - fix_onset;
       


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
        respMat(row, 11) = go_dir;
        respMat(row, 12) = stop_signal;
        respMat(row, 13) = SSD;
        respMat(row, 14) = fixduration;
        respMat(row, 15) = blankduration;
        respMat(row, 16) = goduration;
        
        respMat(row, 17) = c1duration;
        respMat(row, 18) = c2duration;
        respMat(row, 19) = c3duration;
        respMat(row, 20) = c4duration;
        respMat(row, 21) = c5duration;
        respMat(row, 22) = c6duration;
        respMat(row, 23) = c7duration;
        respMat(row, 24) = blank2duration;

       respMat(row, 25) = soa100;
       respMat(row, 26) = soa133;
       respMat(row, 27) = soa167;
       respMat(row, 28) = soa200;
       respMat(row, 29) = deadline;
       respMat(row, 30) = trialduration;

        respMat(row, 31) = rt * 1000; % RT in ms
        respMat(row, 32) = resp;
        respMat(row, 33) = respac;

    end %trial loop

    feedback_setting=[1,1,1]; 
    %block feedback

    % Calculate mean RT for correct responses on go trials AND failed stop trials
    % (stop_signal == 2 & respac == 1) OR (stop_signal == 1 & respac == 1)
    correct_response_trials = respMat(1:tr, 33) == 1 & respMat(1:tr, 31) < 10000; % respac==1 and RT is valid
    num_correct_responses = sum(correct_response_trials);
    
    if num_correct_responses > 0
        mean_rt = mean(respMat(correct_response_trials, 31));
        txt4=['Mean RT: ', num2str(round(mean_rt)), ' ms'];
    else
        txt4=['Mean RT: N/A'];
    end
    
    % Accuracy text
    txt2=['Correct responses: ', num2str(100*(tpb-freq_error_bl-freq_outliers_bl)/(tpb)), ' %'];
    txt3=['Errors: ', num2str(freq_error_bl + freq_outliers_bl)];
    
    %txt5=['Nr errors: ', num2str(freq_error_bl), '. Nr outliers: ', num2str(freq_outliers_bl), '. Nr sucstop: ', num2str(freq_succes_stop_bl)];

   % txt2=['Correct responses: ', num2str(100*(tpb-freq_error_bl-freq_outliers_bl)/(tpb)), ' %'];
   % txt3=['Errors: ', num2str(freq_error_bl + freq_outliers_bl)];
   % txt4=['Mean RT: ', num2str(round(1000*cum_rt_bl/(tpb-freq_error_bl-freq_outliers_bl-freq_succes_stop_bl))), ' ms'];
    
    
    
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
     %Screen('DrawText', window, txt5,xCenter-100,yCenter+60); 

    Screen('TextColor', window, [255 0 0]);
    Screen('DrawText', window, 'Press a button to continue...',xCenter-100,yCenter+90);
    Screen('TextColor', window, txt_color);
    Screen('Flip',window); 

    KbStrokeWait;
    Screen('Flip',window); 

    %set back a few counters for the next block
    cum_rt_bl=0; 
    freq_error_bl=0; 
    freq_outliers_bl=0;
    freq_succes_stop_bl=0;


    % save data at end of each block
    filename = ['WP_2_1f_subj' num2str(pid) '_session' num2str(ss) '_block' num2str(bl)];

    savefile = ['~/Documents/Experiments/stopsignal/' filename '.mat'];

    save(savefile, 'respMat');


end %block loop

KbQueueStop(deviceID)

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