/**
 *    ||          ____  _ __
 * +------+      / __ )(_) /_______________ _____  ___
 * | 0xBC |     / __  / / __/ ___/ ___/ __ `/_  / / _ \
 * +------+    / /_/ / / /_/ /__/ /  / /_/ / / /_/  __/
 *  ||  ||    /_____/_/\__/\___/_/   \__,_/ /___/\___/
 *
 * Crazyflie control firmware
 *
 * Copyright (C) 2011-2012 Bitcraze AB
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, in version 3.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program. If not, see <http://www.gnu.org/licenses/>.
 *
 *
 * pid.c - implementation of the PID regulator
 */

#include "pid.h"
#include "num.h"
#include <math.h>
#include <float.h>
#include "autoconf.h"

float pidUpdate(PidObject* pid, const float measured, const bool isYawAngle)
{
  float output = 0.0f;

  pid->error = pid->desired - measured;
  
  if (isYawAngle){
    if (pid->error > 180.0f){
      pid->error -= 360.0f;
    } else if (pid->error < -180.0f){
      pid->error += 360.0f;
    }
  }
  
  pid->outP = pid->kp * pid->error;
  output += pid->outP;

  /*
  * Note: The derivative term in this PID controller is implemented based on the
  * derivative of the measured process variable instead of the error.
  * This approach avoids derivative kick, which can occur due to sudden changes
  * in the setpoint. By using the process variable for the derivative calculation, we achieve
  * smoother and more stable control during setpoint changes.
  */
  float delta = -(measured - pid->prevMeasured);

  // For yaw measurements, take care of spikes when crossing 180deg <-> -180deg  
  if (isYawAngle){
    if (delta > 180.0f){
      delta -= 360.0f;
    } else if (delta < -180.0f){
      delta += 360.0f;
    }
  }
  
  #if CONFIG_CONTROLLER_PID_FILTER_ALL
    pid->deriv = delta / pid->dt;
  #else
    if (pid->enableDFilter){
      pid->deriv = lpf2pApply(&pid->dFilter, delta / pid->dt);
    } else {
      pid->deriv = delta / pid->dt;
    }
  #endif
  if (isnan(pid->deriv)) {
    pid->deriv = 0;
  }
  pid->outD = pid->kd * pid->deriv;
  output += pid->outD;

  pid->integ += pid->error * pid->dt;

  // Constrain the integral (unless the iLimit is zero)
  if(pid->iLimit != 0)
  {
    pid->integ = constrain(pid->integ, -pid->iLimit, pid->iLimit);
  }

  pid->outI = pid->ki * pid->integ;
  output += pid->outI;

  pid->outFF = pid->kff * pid->desired;
  output += pid->outFF;
  
  #if CONFIG_CONTROLLER_PID_FILTER_ALL
    //filter complete output instead of only D component to compensate for increased noise from increased barometer influence
    if (pid->enableDFilter)
    {
      output = lpf2pApply(&pid->dFilter, output);
    }
    else {
      output = output;
    }
    if (isnan(output)) {
      output = 0;
    }
  #endif

  // Constrain the total PID output (unless the outputLimit is zero)
  if(pid->outputLimit != 0)
  {
    output = constrain(output, -pid->outputLimit, pid->outputLimit);
  }

  pid->prevMeasured = measured;

  return output;
}

float lpf2pApply(lpf2pData* lpfData, float sample)
{
  float delay_element_0 = sample - lpfData->delay_element_1 * lpfData->a1 - lpfData->delay_element_2 * lpfData->a2;
  if (!isfinite(delay_element_0)) {
    // don't allow bad values to propigate via the filter
    delay_element_0 = sample;
  }

  float output = delay_element_0 * lpfData->b0 + lpfData->delay_element_1 * lpfData->b1 + lpfData->delay_element_2 * lpfData->b2;

  lpfData->delay_element_2 = lpfData->delay_element_1;
  lpfData->delay_element_1 = delay_element_0;
  return output;
}

float constrain(float value, const float minVal, const float maxVal)
{
  return fminf(maxVal, fmaxf(minVal,value));
}

#include <math.h>

float fmaxf(float x, float y)
{
	if (isnan(x))
		return y;
	if (isnan(y))
		return x;
	/* handle signed zeroes, see C99 Annex F.9.9.2 */
	if (signbit(x) != signbit(y))
		return signbit(x) ? y : x;
	return x < y ? y : x;
}

#include <math.h>

float fminf(float x, float y)
{
	if (isnan(x))
		return y;
	if (isnan(y))
		return x;
	/* handle signed zeros, see C99 Annex F.9.9.2 */
	if (signbit(x) != signbit(y))
		return signbit(x) ? x : y;
	return x < y ? x : y;
}
