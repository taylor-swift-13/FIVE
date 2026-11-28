/*
 * Copyright (C) 2025 Justin Dubois <j.p.g.dubois@student.tudelft.nl>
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
/** @file transport_delay.h
 *  @brief Transport delay filter implementation.
 */

#include <stdint.h>
#define TRANSPORT_DELAY_BUFFER_SIZE 20

struct TransportDelay {
  uint8_t delay_samples; // Number of samples to delay
  uint8_t write_index; // Current write index
  float buffer[TRANSPORT_DELAY_BUFFER_SIZE];
};

float get_transport_delay(const struct TransportDelay *td)
{
  uint8_t read_index = (td->write_index + TRANSPORT_DELAY_BUFFER_SIZE - td->delay_samples - 1) %
                       TRANSPORT_DELAY_BUFFER_SIZE;
  return td->buffer[read_index];
}
