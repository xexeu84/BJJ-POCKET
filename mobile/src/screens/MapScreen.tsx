import * as Location from 'expo-location';
import { useCallback, useEffect, useMemo, useState } from 'react';
import { ActivityIndicator, Pressable, StyleSheet, Text, View } from 'react-native';
import MapView, { Marker } from 'react-native-maps';

import { ScreenContainer } from '../components/ScreenContainer';
import { SectionCard } from '../components/SectionCard';
import { getAcademiesByCity, getAcademiesNearby, rpcCreateCheckin } from '../services/api';
import { AppTheme } from '../theme/appTheme';
import { Academy } from '../types/domain';

export function MapScreen() {
  const [loading, setLoading] = useState(true);
  const [busyAcademyId, setBusyAcademyId] = useState<string | null>(null);
  const [academies, setAcademies] = useState<Academy[]>([]);
  const [userLocation, setUserLocation] = useState<{ lat: number; lng: number } | null>(null);
  const [nearOnly, setNearOnly] = useState(false);
  const [message, setMessage] = useState('');

  const cityFilter = 'San Diego';

  const academiesWithDistance = useMemo(
    () =>
      academies
        .map((academy) => {
          const hasCoords = typeof academy.lat === 'number' && typeof academy.lng === 'number';
          const distanceKmFromBackend =
            typeof academy.distance_m === 'number' ? Math.max(0, academy.distance_m / 1000) : null;
          const distanceKmFromClient =
            hasCoords && userLocation
              ? haversineKm(userLocation.lat, userLocation.lng, academy.lat as number, academy.lng as number)
              : null;
          const distanceKm = distanceKmFromBackend ?? distanceKmFromClient;
          return { academy, distanceKm };
        })
        .sort((a, b) => {
          if (a.distanceKm == null && b.distanceKm == null) {
            return a.academy.name.localeCompare(b.academy.name);
          }
          if (a.distanceKm == null) {
            return 1;
          }
          if (b.distanceKm == null) {
            return -1;
          }
          return a.distanceKm - b.distanceKm;
        }),
    [academies, userLocation],
  );

  const displayedAcademies = useMemo(
    () =>
      nearOnly
        ? academiesWithDistance.filter((row) => row.distanceKm != null && row.distanceKm <= 10)
        : academiesWithDistance,
    [academiesWithDistance, nearOnly],
  );

  const mapPoints = displayedAcademies
    .map((row) => row.academy)
    .filter(
      (academy): academy is Academy & { lat: number; lng: number } =>
        typeof academy.lat === 'number' && typeof academy.lng === 'number',
    );

  const initialRegion =
    userLocation != null
      ? {
          latitude: userLocation.lat,
          latitudeDelta: 0.15,
          longitude: userLocation.lng,
          longitudeDelta: 0.15,
        }
      : mapPoints.length
        ? {
            latitude: mapPoints[0].lat,
            latitudeDelta: 0.15,
            longitude: mapPoints[0].lng,
            longitudeDelta: 0.15,
          }
        : {
            latitude: 32.7157,
            latitudeDelta: 0.15,
            longitude: -117.1611,
            longitudeDelta: 0.15,
          };

  const resolveCurrentPosition = useCallback(async () => {
    try {
      const permission = await Location.requestForegroundPermissionsAsync();
      if (permission.status !== 'granted') {
        return null;
      }

      const currentPosition = await Location.getCurrentPositionAsync({
        accuracy: Location.Accuracy.Balanced,
      });
      const coords = {
        lat: currentPosition.coords.latitude,
        lng: currentPosition.coords.longitude,
      };
      setUserLocation(coords);
      return coords;
    } catch {
      return null;
    }
  }, []);

  const loadAcademies = useCallback(async () => {
    try {
      setLoading(true);
      setMessage('');
      const coords = await resolveCurrentPosition();

      if (coords) {
        const radiusM = nearOnly ? 10000 : 50000;
        try {
          const data = await getAcademiesNearby(coords.lat, coords.lng, radiusM, 150);
          setAcademies(data);
          if (data.length === 0) {
            setMessage('No hay academias en ese radio. Ajusta distancia o ciudad.');
          }
        } catch {
          const data = await getAcademiesByCity(cityFilter);
          setAcademies(data);
          setMessage('No se pudo usar busqueda por radio. Se muestra lista por ciudad.');
        }
      } else {
        const data = await getAcademiesByCity(cityFilter);
        setAcademies(data);
        setMessage('No se pudo obtener tu ubicacion. Se muestra lista por ciudad.');
      }
    } catch (error) {
      setMessage(errorMessage(error));
    } finally {
      setLoading(false);
    }
  }, [nearOnly, resolveCurrentPosition]);

  const onCheckin = useCallback(async (academyId: string) => {
    try {
      setBusyAcademyId(academyId);
      setMessage('');

      const permission = await Location.requestForegroundPermissionsAsync();
      if (permission.status !== 'granted') {
        setMessage('Se requiere permiso de ubicacion para check-in.');
        return;
      }

      const currentPosition = await Location.getCurrentPositionAsync({
        accuracy: Location.Accuracy.Balanced,
      });
      setUserLocation({
        lat: currentPosition.coords.latitude,
        lng: currentPosition.coords.longitude,
      });

      const result = await rpcCreateCheckin(
        academyId,
        currentPosition.coords.latitude,
        currentPosition.coords.longitude,
      );

      const record = Array.isArray(result) ? result[0] : result;
      if (record?.is_valid) {
        setMessage(`Check-in valido. Distancia: ${record.distance_m ?? '-'} m.`);
      } else {
        setMessage(`Check-in rechazado: ${record?.validation_reason ?? 'error_desconocido'}.`);
      }
    } catch (error) {
      setMessage(errorMessage(error));
    } finally {
      setBusyAcademyId(null);
    }
  }, []);

  useEffect(() => {
    void loadAcademies();
  }, [loadAcademies]);

  return (
    <ScreenContainer
      title="Mapa de Dojos"
      subtitle="Explora academias reales, haz check-in y desbloquea progreso."
    >
      <SectionCard
        title="Academias Cercanas"
        subtitle={`Fuente live de Supabase (${userLocation ? 'radio real' : cityFilter})`}
        rightLabel={loading ? 'Cargando' : `${displayedAcademies.length} dojos`}
      >
        <MapView key={`${initialRegion.latitude}-${initialRegion.longitude}`} initialRegion={initialRegion} style={styles.map}>
          {userLocation ? (
            <Marker
              coordinate={{ latitude: userLocation.lat, longitude: userLocation.lng }}
              pinColor={AppTheme.colors.success}
              title="Tu posicion"
            />
          ) : null}
          {mapPoints.map((academy) => (
            <Marker
              coordinate={{ latitude: academy.lat, longitude: academy.lng }}
              description={`${academy.city}, ${academy.country}`}
              key={academy.id}
              pinColor={academy.verified ? AppTheme.colors.primary : AppTheme.colors.accent}
              title={academy.name}
            />
          ))}
        </MapView>
        {loading ? (
          <ActivityIndicator color={AppTheme.colors.primary} />
        ) : (
          <>
            <View style={styles.toolbar}>
              <Pressable style={styles.refreshButton} onPress={() => void loadAcademies()}>
                <Text style={styles.refreshButtonLabel}>Refrescar academias</Text>
              </Pressable>
              <Pressable
                style={[styles.refreshButton, nearOnly ? styles.nearButtonActive : null]}
                onPress={() => setNearOnly((prev) => !prev)}
              >
                <Text style={styles.refreshButtonLabel}>{nearOnly ? 'Mostrando <= 10km' : 'Filtrar <= 10km'}</Text>
              </Pressable>
            </View>
            {displayedAcademies.map(({ academy, distanceKm }) => (
              <MapRow
                academy={academy}
                busy={busyAcademyId === academy.id}
                distanceLabel={distanceKm == null ? 'sin distancia' : `${distanceKm.toFixed(1)} km`}
                key={academy.id}
                onCheckin={onCheckin}
              />
            ))}
            {displayedAcademies.length === 0 ? <Text style={styles.copy}>No hay academias para mostrar.</Text> : null}
          </>
        )}
      </SectionCard>

      <SectionCard title="Check-in" subtitle="Reglas anti-cheat activas en backend">
        <Text style={styles.copy}>Distancia maxima 120 m</Text>
        <Text style={styles.copy}>1 check-in por academia por dia</Text>
        <Text style={styles.copy}>Cooldown 60 min entre academias distintas</Text>
        {message ? <Text style={styles.status}>{message}</Text> : null}
      </SectionCard>
    </ScreenContainer>
  );
}

function MapRow({
  academy,
  busy,
  distanceLabel,
  onCheckin,
}: {
  academy: Academy;
  busy: boolean;
  distanceLabel: string;
  onCheckin: (academyId: string) => void;
}) {
  return (
    <View style={styles.row}>
      <View style={styles.rowLeft}>
        <Text style={styles.rowLabel}>{academy.name}</Text>
        <Text style={styles.rowMeta}>
          {academy.city}, {academy.country}
        </Text>
      </View>
      <Text style={styles.distance}>{distanceLabel}</Text>
      <Pressable disabled={busy} onPress={() => onCheckin(academy.id)} style={styles.checkinButton}>
        {busy ? (
          <ActivityIndicator color="#111827" />
        ) : (
          <Text style={styles.checkinButtonLabel}>Check-in</Text>
        )}
      </Pressable>
    </View>
  );
}

function errorMessage(error: unknown): string {
  if (error instanceof Error) {
    return error.message;
  }
  return 'Ocurrio un error inesperado.';
}

function haversineKm(lat1: number, lng1: number, lat2: number, lng2: number): number {
  const toRadians = (value: number) => (value * Math.PI) / 180;
  const earthRadiusKm = 6371;
  const dLat = toRadians(lat2 - lat1);
  const dLng = toRadians(lng2 - lng1);
  const a =
    Math.sin(dLat / 2) * Math.sin(dLat / 2) +
    Math.cos(toRadians(lat1)) * Math.cos(toRadians(lat2)) * Math.sin(dLng / 2) * Math.sin(dLng / 2);
  return 2 * earthRadiusKm * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}

const styles = StyleSheet.create({
  row: {
    alignItems: 'center',
    borderBottomColor: AppTheme.colors.border,
    borderBottomWidth: 1,
    flexDirection: 'row',
    gap: AppTheme.spacing.sm,
    justifyContent: 'space-between',
    paddingVertical: 10,
  },
  rowLeft: {
    flex: 1,
    gap: 2,
  },
  rowLabel: {
    color: AppTheme.colors.text,
    fontSize: 14,
    fontWeight: '600',
  },
  rowMeta: {
    color: AppTheme.colors.textMuted,
    fontSize: 12,
  },
  distance: {
    color: AppTheme.colors.accent,
    fontSize: 12,
    fontWeight: '700',
  },
  map: {
    borderRadius: AppTheme.radius.md,
    height: 220,
    width: '100%',
  },
  checkinButton: {
    alignItems: 'center',
    backgroundColor: AppTheme.colors.primary,
    borderRadius: AppTheme.radius.md,
    justifyContent: 'center',
    minHeight: 40,
    paddingHorizontal: AppTheme.spacing.md,
  },
  checkinButtonLabel: {
    color: '#111827',
    fontSize: 13,
    fontWeight: '800',
  },
  toolbar: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: AppTheme.spacing.xs,
  },
  refreshButton: {
    alignSelf: 'flex-start',
    borderColor: AppTheme.colors.border,
    borderRadius: AppTheme.radius.md,
    borderWidth: 1,
    paddingHorizontal: AppTheme.spacing.md,
    paddingVertical: 8,
  },
  nearButtonActive: {
    backgroundColor: AppTheme.colors.surfaceAlt,
  },
  refreshButtonLabel: {
    color: AppTheme.colors.text,
    fontSize: 12,
    fontWeight: '700',
  },
  copy: {
    color: AppTheme.colors.textMuted,
    fontSize: 13,
  },
  status: {
    color: AppTheme.colors.accent,
    fontSize: 13,
    marginTop: AppTheme.spacing.xs,
  },
});
