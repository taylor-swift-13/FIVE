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
#include "stat_types.h"

float variance_f(float *array, uint32_t n_elements)
{
  return covariance_f(array, array, n_elements);
}

float covariance_f(float *arr1, float *arr2, uint32_t n_elements)
{
  if (n_elements == 0) {
    // Note that something else is wrong if you want the covariance of 0 samples.
    return 0.f;
  }
  // Determine means for each vector:
  float sumX = 0.f, sumY = 0.f, sumXY = 0.f;

  // Determine the covariance:
  uint32_t i;
  for (i = 0; i < n_elements; i++) {
    sumX += arr1[i];
    sumY += arr2[i];
    sumXY += arr1[i] * arr2[i];
  }
  return (sumXY / n_elements - sumX * sumY / (n_elements * n_elements));
}
