import {Coordinates} from '../dtos/global/coordinates.model';

// Service to calculate great-circle distance (distance between two points on a sphere) using Haversine Formula

export interface BoundingBoxCords {
  minLat: number;
  maxLat: number;
  minLon: number;
  maxLon: number;
}

export class CoordinatesHelper {
  R : number = 6371; //earth's radius (km)

  distance(pointA: Coordinates, pointB: Coordinates): number {
    const toRadians = (degrees: number): number => degrees * (Math.PI / 180);

    const dLat = toRadians(pointB.latitude - pointA.latitude);
    const dLon = toRadians(pointB.longitude - pointA.longitude);
    const lat1 = toRadians(pointA.latitude);
    const lat2 = toRadians(pointB.latitude);

    const a = //Half the chord length squared (a normalized distance)
      Math.sin(dLat / 2) * Math.sin(dLat / 2) +
      Math.cos(lat1) * Math.cos(lat2) * Math.sin(dLon / 2) * Math.sin(dLon / 2);

    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a)) //Angular distance in radians along the Earth’s surface

    const distance = this.R * c;
    return distance;
  }

  boundingBoxCords(cords: Coordinates): BoundingBoxCords {
    const radius = 10;
    const latDiff = (radius / this.R) * (180 / Math.PI);
    const lonDiff =
      (radius / (this.R * Math.cos((cords.latitude * Math.PI) / 180))) *
      (180 / Math.PI);

    return {
      minLat: cords.latitude - latDiff,
      maxLat: cords.latitude + latDiff,
      minLon: cords.longitude - lonDiff,
      maxLon: cords.longitude + lonDiff,
    };
  }
}
