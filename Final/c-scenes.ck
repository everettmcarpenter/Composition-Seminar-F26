@import "c-basescene.ck"

// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
//                      doc
// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
//      scenes act as modular "parsers". they each have a function called
//      "handleInput" which is passed as midi msg, midi out.
//      the midi msg is the next message in a midi input stream such as a piano
//      this means it will contain note on and off messages, along with ccs
//      midi out is where the scene should send any responses it has to the input  
//      each of the below scenes extends a base class which contains 128 events 
//      for note on signaling and note off signaling, as well as boolean states
//      for presently depressed keys. scenes should handle state updates on their
//      own.
// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 

public class Dummy extends Scene
{
    fun void Dummy( GlobalStates handler )
    {
        handler @=> states; // now we have universal knowledge of note states
    }

    fun void handleInput( MidiMsg msg, MidiOut @ out )
    {
        updateState( msg );
    }
}

public class Alpha extends Scene
{
    fun void Alpha( GlobalStates handler )
    {
        handler @=> states; // now we have universal knowledge of note states
    }
}

public class Beta extends Scene
{
    fun void Beta( GlobalStates handler )
    {
        handler @=> states; // now we have universal knowledge of note states
    }
}

public class Gamma extends Scene
{
    fun void Gamma( GlobalStates handler )
    {
        handler @=> states; // now we have universal knowledge of note states
    }

    // how does this scene respond?
    // when this scene is active, all midi messages are sent to it
    // no other processing should be done
    fun void handleInput( MidiMsg msg, MidiOut @ out )
    {
        // state update
        updateState( msg );

        // handle input
        if( msg.data1 == MidiCodes.CC )
        {
            ;
        }
        else if( msg.data1 == MidiCodes.NOTEON )
        {
            ;
        }
        else if( msg.data1 == MidiCodes.NOTEOFF )
        {
            ;
        }
    }
}

public class Phi extends Scene
{
    fun void Phi( GlobalStates handler )
    {
        handler @=> states; // now we have universal knowledge of note states
    }
}

public class Pi extends Scene
{
    fun void Pi( GlobalStates handler )
    {
        handler @=> states; // now we have universal knowledge of note states
    }
}

public class Epsilon extends Scene
{
    fun void Epsilon( GlobalStates handler )
    {
        handler @=> states; // now we have universal knowledge of note states
    }

    37 => int db2;
    53 => int f3;
    60 => int c4;
    68 => int ab4;

    35 => int b1;

    61 => int cs4;
    67 => int g4;
    
    59 => int b3;
    66 => int fs4;
    55 => int g3;
    

    1.0 => float volume;

    // how does this scene respond?
    // when this scene is active, all midi messages are sent to it
    // no other processing should be done
    fun void handleInput( MidiMsg msg, MidiOut @ out )
    {
        // state update
        updateState( msg );

        // handle input
        if( msg.data1 == MidiCodes.CC )
        {
            if( msg.data2 == MidiCodes.EXPRESSION_ONE )
            {
                MidiTools.midi2float( msg.data3 ) => volume;
                <<< "probability volume: ", volume, msg.data3 >>>;
            }
        }
        else if( msg.data1 == MidiCodes.NOTEON )
        {
            if( msg.data3 )
            {
                <<< msg.data2, states.noteStates[msg.data2], msg.data3 >>>;
                // bar 1, bernouli style
                if( states.noteStates[db2] && states.noteStates[f3] && states.noteStates[c4] && states.noteStates[ab4] )
                {
                    <<< "bar 1: ", "db2", states.noteStates[db2], " f3: ", states.noteStates[f3], " c4: ", states.noteStates[c4], " ab4: ", states.noteStates[ab4] >>>;
                    if( Math.randomf() < 0.28 )
                    {
                        this.children << spork ~ outStack( [81], // a5
                                                            [Math.round( msg.data3 * volume ) $ int],
                                                            0::ms,
                                                            states.released[db2],
                                                            out );
                    }
                    if( Math.randomf() < 0.35 )
                    {
                        this.children << spork ~ outStack( [83], // b5
                                                            [Math.round( msg.data3 * volume ) $ int],
                                                            0::ms,
                                                            states.released[db2],
                                                            out );
                    }
                    if( Math.randomf() < 0.40 )
                    {
                        this.children << spork ~ outStack( [89], // f6
                                                            [Math.round( msg.data3 * volume ) $ int],
                                                            0::ms,
                                                            states.released[db2],
                                                            out );
                    }
                } // bar 2
                else if( states.noteStates[b1] && states.noteStates[f3] && states.noteStates[c4] && states.noteStates[ab4] )
                {
                    <<< "bar 2: ", "b1", states.noteStates[b1], " f3: ", states.noteStates[f3], " c4: ", states.noteStates[c4], " ab4: ", states.noteStates[ab4] >>>;
                    if( Math.randomf() < 0.42 )
                    {
                        this.children << spork ~ outStack( [75], // eb5
                                                            [Math.round( msg.data3 * volume ) $ int],
                                                            0::ms,
                                                            states.released[b1],
                                                            out );
                    }
                    if( Math.randomf() < 0.80 )
                    {
                        this.children << spork ~ outStack( [84], // c6
                                                            [Math.round( msg.data3 * volume ) $ int],
                                                            0::ms,
                                                            states.released[b1],
                                                            out );
                    }
                    if( Math.randomf() < 0.72 )
                    {
                        this.children << spork ~ outStack( [100], // e7
                                                            [Math.round( msg.data3 * volume ) $ int],
                                                            0::ms,
                                                            states.released[b1],
                                                            out );
                    }
                } // bar 3
                else if( states.noteStates[b1] && states.noteStates[f3] && states.noteStates[cs4] && states.noteStates[g4] )
                {
                    <<< "bar 3: ", "b1", states.noteStates[b1], " f3: ", states.noteStates[f3], " cs4: ", states.noteStates[cs4], " g4: ", states.noteStates[g4] >>>;
                    if( Math.randomf() < 0.91 )
                    {
                        this.children << spork ~ outStack( [79], // g5
                                                            [Math.round( msg.data3 * volume ) $ int],
                                                            0::ms,
                                                            states.released[b1],
                                                            out );
                    }
                    if( Math.randomf() < 0.62 )
                    {
                        this.children << spork ~ outStack( [84], // c6
                                                            [Math.round( msg.data3 * volume ) $ int],
                                                            0::ms,
                                                            states.released[b1],
                                                            out );
                    }
                    if( Math.randomf() < 0.72 )
                    {
                        this.children << spork ~ outStack( [86], // d6
                                                            [Math.round( msg.data3 * volume ) $ int],
                                                            0::ms,
                                                            states.released[b1],
                                                            out );
                    }
                } // bar 4
                else if( states.noteStates[b1] && states.noteStates[g3] && states.noteStates[b3] && states.noteStates[fs4] )
                {
                    <<< "bar 4: ", "b1", states.noteStates[b1], " g3: ", states.noteStates[g3], " b3: ", states.noteStates[b3], " fs4: ", states.noteStates[fs4] >>>;
                    if( Math.randomf() < 0.55 )
                    {
                        this.children << spork ~ outStack( [fs4 + 12], // fs5
                                                            [Math.round( msg.data3 * volume ) $ int],
                                                            0::ms,
                                                            states.released[b1],
                                                            out );
                    }
                    if( Math.randomf() < 0.64 )
                    {
                        this.children << spork ~ outStack( [81], // a5
                                                            [Math.round( msg.data3 * volume ) $ int],
                                                            0::ms,
                                                            states.released[b1],
                                                            out );
                    }
                    if( Math.randomf() < 0.91 )
                    {
                        this.children << spork ~ outStack( [95], // b6
                                                            [Math.round( msg.data3 * volume ) $ int],
                                                            0::ms,
                                                            states.released[b1],
                                                            out );
                    }
                }
            }
        }
        else if( msg.data1 == MidiCodes.NOTEOFF )
        {
            ;
        }
    }
}

public class Rho extends Scene
{
    fun void Rho( GlobalStates handler )
    {
        handler @=> states; // now we have universal knowledge of note states
    }
}

public class Lambda extends Scene
{
    fun void Lambda( GlobalStates handler )
    {
        handler @=> states; // now we have universal knowledge of note states
    }

    77 => int f5;
    74 => int d5;
    70 => int bb4;
    69 => int a4;
    73 => int cs5;

    // init with the desired extensions
    this.extend(
        [
            [ f5, a4 + 24 ],
            [ d5, a4 + 24 ],
            [ bb4, d5 + 24 ],
            [ a4, a4 + 24 ],
            [ cs5, f5 + 13 ]
        ]    
    );

    // how does this scene respond?
    // when this scene is active, all midi messages are sent to it
    // no other processing should be done
    fun void handleInput( MidiMsg msg, MidiOut @ out )
    {
        // state update
        updateState( msg );

        // handle input
        if( msg.data1 == MidiCodes.CC )
        {
            ;
        }
        else if( msg.data1 == MidiCodes.NOTEON )
        {
            if( msg.data3 )
            {
                for( int i; i < extensions.roots.size(); i++ )
                {
                    if( msg.data2 == extensions.roots[i] ) // look up the notes which we are applying extensions to
                    {
                        // handle extensions push into stack of shreds
                        this.children << spork ~ outStack( extensions.extensions[msg.data2], 
                                                           createVelocityRow( msg.data3, 2, 12 ), 
                                                           0::ms, 
                                                           states.released[msg.data2], 
                                                           out );
                    }
                }
            }
        }
        else if( msg.data1 == MidiCodes.NOTEOFF )
        {
            ;
        }
    }
}

// scene theta !
// extension of A + Db
// slow repetition of extensions as note is held
public class Theta extends Scene
{
    67 => int g4;
    69 => int a4;
    73 => int db5;
    76 => int e5;

    fun void Theta( GlobalStates handler )
    {
        handler @=> states; // now we have universal knowledge of note states
    }

    // init with the desired extensions
    this.extend(
        [
            [ a4, 60 ], // A4 + C4
            [ db5, 86, 93 ], // Db5 + D6 + A6
            [ g4, 71, g4 - 12, g4 - 2 ],
            [ e5, e5 + 12, e5 + 5, e5 + 7 ],
        ]    
    );

    // how does this scene respond?
    // when this scene is active, all midi messages are sent to it
    // no other processing should be done
    fun void handleInput( MidiMsg msg, MidiOut @ out )
    {
        // state update
        updateState( msg );

        // handle input
        if( msg.data1 == MidiCodes.CC )
        {
            ;
        }
        else if( msg.data1 == MidiCodes.NOTEON )
        {
            if( msg.data3 )
            {
                for( int i; i < extensions.roots.size(); i++ )
                {
                    if( msg.data2 == extensions.roots[i] ) // look up the notes which we are applying extensions to
                    {
                        // handle extensions push into stack of shreds
                        this.children << spork ~ outStack( extensions.extensions[msg.data2], 
                                                           createVelocityRow( msg.data3, 4, 12 ), 
                                                           1::ms, 
                                                           states.released[msg.data2], 
                                                           out );
                        /* if we're playing the full chord
                        if( states.noteStates[a4] && states.noteStates[db5] )
                        {
                            this.children << spork ~ firstChordTimer( out );
                        }
                        else if( states.noteStates[g4] && states.noteStates[e5] )
                        {
                            this.children << spork ~ secondChordTimer( out );
                        }
                        */
                    }
                }
            }
            <<< "A4", states.noteStates[a4], "Db5", states.noteStates[db5], "G4", states.noteStates[g4], "E5", states.noteStates[e5] >>>;
        }
        else if( msg.data1 == MidiCodes.NOTEOFF )
        {
            ;
        }
    }

    // wait
    fun void firstChordTimer( MidiOut @ out )
    {
        // states
        int phraseStates[128];
        extensions.extensions[db5] @=> int intervals[];
        // exit event
        Event exit;
        // while
        while( states.noteStates[a4] && states.noteStates[db5] )
        {
            // decide octave
            Math.random2( -4, 2 ) => int oct; 
            // decide interval
            Math.random2( 0, intervals.size() - 1 ) => int intervalIdx;
            
            // shift 
            ( oct * 12 ) + 48 => int note;

            if( Math.randomf() < 0.25 )
            {
                if( !phraseStates[note] )
                {
                    Math.random2( 1, 8 ) * 8 => int length;
                    this.children << spork ~ outPhrase( repetition( [ note ], length ), interleaveNoteOff( crescendo( length, 20, 120 ), 0 ), [ ( 1 + Math.abs( oct ) ) * 140::ms, 40::ms ], exit, out );
                    1 => phraseStates[note];
               }
            }
            500::ms => now;
        }
        // we broke the loop!
        exit.broadcast();
    } 

    // wait
    fun void secondChordTimer( MidiOut @ out )
    {
        // states
        int phraseStates[128];
        // intervals
        [ 5, 7, 14 ] @=> int intervals[];
        // exit event
        Event exit;
        // while
        while( states.noteStates[g4] && states.noteStates[e5] )
        {
            int note;
            // decide which note
            if( Math.randomf() < 0.5 )
                g4 => note;
            else 
                e5 => note; 
            // decide octave
            Math.random2( -4, 3 ) => int oct; 
            // decide interval
            Math.random2( 0, intervals.size() - 1 ) => int intervalIdx;
            
            // shift 
            ( oct * 12 ) + note + intervals[intervalIdx] => note;

            if( Math.randomf() < 0.25 )
            {
                if( !phraseStates[note] )
                {
                    Math.random2( 1, 8 ) * 8 => int length;
                    this.children << spork ~ outPhrase( repetition( [ note, note + 3, note + 4, note + 12 ], length ), interleaveNoteOff( crescendo( 2 * length, 35, 85 ), 0 ), [ 148::ms, 1::ms ], exit, out );
                    1 => phraseStates[note];
                }
            }
            2000::ms => now;
        }
        // we broke the loop!
        exit.broadcast();
    } 
}
