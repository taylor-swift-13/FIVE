/*
 * Copyright (C) 2020 Gautier Hattenberger <gautier.hattenberger@enac.fr>
 *
 * This file is part of paparazzi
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

#ifndef FIVE_KALMAN_TYPES_H
#define FIVE_KALMAN_TYPES_H
#include <stdint.h>
#include <math.h>
#define SIMPLE_KINEMATIC_KALMAN_DIM 6
#define SIMPLE_KINEMATIC_KALMAN_SPEED_HORIZONTAL 1
#define SIMPLE_KINEMATIC_KALMAN_SPEED_VERTICAL 2
#define SIMPLE_KINEMATIC_KALMAN_SPEED_3D 3
struct FloatVect3 {
  float x;
  float y;
  float z;
};
struct SimpleKinematicKalman {
  float state[SIMPLE_KINEMATIC_KALMAN_DIM];                               ///< state vector
  float P[SIMPLE_KINEMATIC_KALMAN_DIM][SIMPLE_KINEMATIC_KALMAN_DIM];      ///< covariance matrix
  float Q[SIMPLE_KINEMATIC_KALMAN_DIM][SIMPLE_KINEMATIC_KALMAN_DIM];      ///< process noise matrix
  float F[SIMPLE_KINEMATIC_KALMAN_DIM][SIMPLE_KINEMATIC_KALMAN_DIM];      ///< dynamic matrix
  float Hp[SIMPLE_KINEMATIC_KALMAN_DIM / 2][SIMPLE_KINEMATIC_KALMAN_DIM]; ///< observation matrix for position
  float Hs[SIMPLE_KINEMATIC_KALMAN_DIM / 2][SIMPLE_KINEMATIC_KALMAN_DIM]; ///< observation matrix for speed
  float r;                                                                ///< measurement noise (assumed the same for all anchors)
  float dt;                                                               ///< prediction step (in seconds)
};
#define MAKE_MATRIX_PTR(_ptr, _mat, _rows) \
  float * _ptr[_rows]; \
  { \
    int __i; \
    for (__i = 0; __i < _rows; __i++) { _ptr[__i] = &_mat[__i][0]; } \
  }

void float_mat_invert(float **o, float **mat, const int n);

static inline void float_mat_transpose(float **o, float **a, const int n, const int m)
{
  int i, j;
  for (i = 0; i < n; i++) {
    for (j = 0; j < m; j++) {
      o[j][i] = a[i][j];
    }
  }
}

static inline void float_mat_mul(float **o, float **a, float **b, const int m, const int n, const int l)
{
  int i, j, k;
  for (i = 0; i < m; i++) {
    for (j = 0; j < l; j++) {
      o[i][j] = 0.;
      for (k = 0; k < n; k++) {
        o[i][j] += a[i][k] * b[k][j];
      }
    }
  }
}

static inline void float_mat_vect_mul(float *o, float **a, const float *b, const int m, const int n)
{
  int i, j;
  for (i = 0; i < m; i++) {
    o[i] = 0;
    for (j = 0; j < n; j++) {
      o[i] += a[i][j] * b[j];
    }
  }
}

static inline void float_vect_diff(float *o, const float *a, const float *b, const int n)
{
  int i;
  for (i = 0; i < n; i++) { o[i] = a[i] - b[i]; }
}

static inline void float_vect_add(float *a, const float *b, const int n)
{
  int i;
  for (i = 0; i < n; i++) { a[i] += b[i]; }
}
#endif
