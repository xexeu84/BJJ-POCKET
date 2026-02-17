import { createBottomTabNavigator } from '@react-navigation/bottom-tabs';

import { CardsScreen } from '../screens/CardsScreen';
import { ClassroomScreen } from '../screens/ClassroomScreen';
import { KidsScreen } from '../screens/KidsScreen';
import { MapScreen } from '../screens/MapScreen';
import { MissionsScreen } from '../screens/MissionsScreen';
import { OpenMatScreen } from '../screens/OpenMatScreen';
import { ProfileScreen } from '../screens/ProfileScreen';
import { RankingScreen } from '../screens/RankingScreen';
import { AppTheme } from '../theme/appTheme';
import { RootTabParamList } from './types';

const Tab = createBottomTabNavigator<RootTabParamList>();

export function AppNavigator() {
  return (
    <Tab.Navigator
      screenOptions={{
        headerStyle: {
          backgroundColor: AppTheme.colors.surface,
        },
        headerTintColor: AppTheme.colors.text,
        tabBarActiveTintColor: AppTheme.colors.primary,
        tabBarInactiveTintColor: AppTheme.colors.textMuted,
        tabBarStyle: {
          backgroundColor: AppTheme.colors.surface,
          borderTopColor: AppTheme.colors.border,
        },
      }}
    >
      <Tab.Screen name="Cards" component={CardsScreen} options={{ title: 'Cartas' }} />
      <Tab.Screen name="Class" component={ClassroomScreen} options={{ title: 'Clase' }} />
      <Tab.Screen name="Map" component={MapScreen} options={{ title: 'Mapa' }} />
      <Tab.Screen name="Kids" component={KidsScreen} options={{ title: 'Kids' }} />
      <Tab.Screen name="Missions" component={MissionsScreen} options={{ title: 'Misiones' }} />
      <Tab.Screen name="Ranking" component={RankingScreen} options={{ title: 'Ranking' }} />
      <Tab.Screen name="OpenMat" component={OpenMatScreen} options={{ title: 'Open Mat' }} />
      <Tab.Screen name="Profile" component={ProfileScreen} options={{ title: 'Perfil' }} />
    </Tab.Navigator>
  );
}
