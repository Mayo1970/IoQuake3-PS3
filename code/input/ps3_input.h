/* ps3_input.h -- DS3 controller input via libpad. */

#ifndef PS3_INPUT_H
#define PS3_INPUT_H

void     PS3_Input_Init(void);
void     PS3_Input_Shutdown(void);
void     PS3_Input_Frame(void);
qboolean PS3_Input_QuitPressed(void);
void     PS3_SetRumble(uint8_t large, uint8_t small_motor, int durationMs);
#ifdef DREAMCAST
void     PS3_SetRumbleLocal(int local);     /* split screen player that the next rumbles go to, -1 = first pad */
#else
qboolean PS3_Input_MouseActive(void);
#endif

#endif /* PS3_INPUT_H */
