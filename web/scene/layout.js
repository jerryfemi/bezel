// How big the device is in the frame. Text boxes sit freely on top and
// never push the device around; the user places both.
import { FRAME_HEIGHT } from './stage.js';

/**
 * Scales the device pivot so it fits the frame. Wide devices (laptops, a
 * tablet on a keyboard) shrink to fit the frame's width; devices are prepared
 * 1 unit tall, so [deviceWidth] is their width-to-height.
 */
export function placeDevice(pivot, aspect, deviceWidth = 0.5) {
  const visibleWidth = FRAME_HEIGHT * aspect;
  pivot.position.set(0, 0, 0);
  pivot.scale.setScalar(Math.min(1, (visibleWidth * 0.86) / deviceWidth));
}
