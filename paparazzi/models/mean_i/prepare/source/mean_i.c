/*
 * Copyright (C) 2017 Kirk Scheper
 *
 * This file is part of paparazzi.
 *
 * paparazzi is free software; you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; either version 2, or (at your option)
 * any later version.
 *
 * paparazzi is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with paparazzi; see the file COPYING.  If not, see
 * <http://www.gnu.org/licenses/>.
 */


#include <stdint.h>

int32_t mean_i(int32_t *array, uint32_t n_elements)
{

  if (n_elements == 0) {
    // Note that something else is wrong if you want the mean of 0 samples.
    return 0;
  }
  // determine the mean for the vector:
  float sum = 0.f;
  uint32_t i;
  for (i = 0; i < n_elements; i++) {
    sum += (float)array[i];
  }
  return (int32_t)(sum / n_elements);
}
