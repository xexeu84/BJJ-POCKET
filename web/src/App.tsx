import { useEffect, useMemo, useState } from 'react';
import type { FormEvent } from 'react';
import {
  bootstrapMyPortalWorkspace,
  contributeToCampaign,
  createClassSession,
  createCrowdfundingCampaign,
  createWomenSupportGroup,
  getMyCollectibleCards,
  getMyFederationLinks,
  getMyProfile,
  getSessionUser,
  joinWomenSupportGroup,
  listAcademies,
  listActiveCrowdfundingCampaigns,
  listMyOwnedAcademies,
  listUpcomingBjjEvents,
  listUpcomingChampionshipEvents,
  listUpcomingClassSessions,
  listWomenSupportGroups,
  myCrowdfundingSummary,
  mySafetyReports,
  recordSchoolFinanceEntry,
  schoolBusinessDashboardSummary,
  signIn,
  signOut,
  signUp,
  submitSafetyReport,
  syncFederationByMember,
  upsertAcademyBusinessPlan,
  upsertAcademyStudentEnrollment,
  upsertMyProfile,
} from './lib/api';
import {
  clearRuntimeSupabaseConfig,
  getSupabaseConfig,
  hasSupabaseConfigured,
  saveRuntimeSupabaseConfig,
} from './lib/supabase';

type TabId =
  | 'overview'
  | 'classes'
  | 'events'
  | 'crowdfunding'
  | 'safety'
  | 'school_os'
  | 'federation_cards';

const tabs: Array<{ id: TabId; label: string; hint: string; tag: string }> = [
  { id: 'overview', label: 'Overview', hint: 'estado global de producto', tag: 'hub' },
  { id: 'classes', label: 'Clases', hint: 'sesiones y control docente', tag: 'dojo' },
  { id: 'events', label: 'Eventos', hint: 'campeonatos y calendario BJJ', tag: 'arena' },
  { id: 'crowdfunding', label: 'Crowdfunding', hint: 'campanas y aportes', tag: 'boost' },
  { id: 'safety', label: 'Safety', hint: 'antiacoso y grupos femeninos', tag: 'shield' },
  { id: 'school_os', label: 'School OS', hint: 'gestion academias (B2B)', tag: 'ops' },
  { id: 'federation_cards', label: 'Federaciones + Cartas', hint: 'sync y coleccionables', tag: 'vault' },
];

type Msg = { type: 'ok' | 'error'; text: string } | null;

export default function App() {
  const [configured, setConfigured] = useState<boolean>(hasSupabaseConfigured());
  const [cfgUrl, setCfgUrl] = useState(getSupabaseConfig()?.url ?? '');
  const [cfgKey, setCfgKey] = useState(getSupabaseConfig()?.anonKey ?? '');
  const [showConfig, setShowConfig] = useState<boolean>(!hasSupabaseConfigured());
  const [activeTab, setActiveTab] = useState<TabId>('overview');
  const [userEmail, setUserEmail] = useState<string | null>(null);
  const [authMode, setAuthMode] = useState<'login' | 'signup'>('login');
  const [authEmail, setAuthEmail] = useState('escueladebjjpuertadelangel@gmail.com');
  const [authPassword, setAuthPassword] = useState('Estaesfacil22@');
  const [msg, setMsg] = useState<Msg>(null);
  const [loading, setLoading] = useState(false);
  const [kidsMode, setKidsMode] = useState(false);

  const [profile, setProfile] = useState<Record<string, unknown> | null>(null);
  const [academiesCount, setAcademiesCount] = useState(0);
  const [upcomingEventsCount, setUpcomingEventsCount] = useState(0);
  const [activeCampaignsCount, setActiveCampaignsCount] = useState(0);
  const [mySafetyOpenCount, setMySafetyOpenCount] = useState(0);

  const [classSessions, setClassSessions] = useState<Array<Record<string, unknown>>>([]);
  const [upcomingChampionships, setUpcomingChampionships] = useState<Array<Record<string, unknown>>>([]);
  const [upcomingBjjEvents, setUpcomingBjjEvents] = useState<Array<Record<string, unknown>>>([]);
  const [campaigns, setCampaigns] = useState<Array<Record<string, unknown>>>([]);
  const [safetyReports, setSafetyReports] = useState<Array<Record<string, unknown>>>([]);
  const [womenGroups, setWomenGroups] = useState<Array<Record<string, unknown>>>([]);
  const [cards, setCards] = useState<Array<Record<string, unknown>>>([]);
  const [federationLinks, setFederationLinks] = useState<Array<Record<string, unknown>>>([]);
  const [crowdSummary, setCrowdSummary] = useState<Record<string, unknown> | null>(null);
  const [schoolSummary, setSchoolSummary] = useState<Record<string, unknown> | null>(null);
  const [workspaceAcademyId, setWorkspaceAcademyId] = useState<string>('');

  useEffect(() => {
    void loadAuthUser();
  }, [configured]);

  useEffect(() => {
    if (userEmail) {
      void loadDashboard();
    }
  }, [userEmail]);

  useEffect(() => {
    if (!configured) {
      setShowConfig(true);
    }
  }, [configured]);

  const isAuthenticated = Boolean(userEmail);
  const missionProgress = Math.min(
    100,
    academiesCount * 5 + upcomingEventsCount * 3 + activeCampaignsCount * 7 + Math.max(0, 20 - mySafetyOpenCount) * 2,
  );
  const visibleTabs = kidsMode
    ? tabs.filter((tab) => ['overview', 'classes', 'events', 'federation_cards'].includes(tab.id))
    : tabs;

  async function loadAuthUser() {
    if (!configured) return;
    try {
      const user = await getSessionUser();
      setUserEmail(user?.email ?? null);
    } catch (error) {
      const text = toError(error);
      if (text.toLowerCase().includes('unexpected end of json input')) {
        setConfigured(false);
        setMsg({
          type: 'error',
          text: 'Config Supabase invalida. Revisa URL/ANON KEY y guarda de nuevo.',
        });
        return;
      }
      setMsg({ type: 'error', text });
    }
  }

  async function loadDashboard() {
    setLoading(true);
    setMsg(null);
    try {
      const [
        myProfile,
        academies,
        champs,
        bjjEvents,
        activeCampaigns,
        myReports,
        sessions,
        myCards,
        myLinks,
        summary,
        myOwnedAcademies,
      ] = await Promise.all([
        getMyProfile(),
        listAcademies(),
        listUpcomingChampionshipEvents(20),
        listUpcomingBjjEvents(20),
        listActiveCrowdfundingCampaigns(20),
        mySafetyReports(100),
        listUpcomingClassSessions(30),
        getMyCollectibleCards(30),
        getMyFederationLinks(30),
        myCrowdfundingSummary(),
        listMyOwnedAcademies(10),
      ]);
      setProfile(myProfile ?? null);
      setAcademiesCount(academies.length);
      setUpcomingEventsCount(champs.length + bjjEvents.length);
      setActiveCampaignsCount(activeCampaigns.length);
      setMySafetyOpenCount(
        myReports.filter((r: Record<string, unknown>) => !['resolved', 'dismissed'].includes(String(r.status ?? '')))
          .length,
      );
      setClassSessions(sessions);
      setUpcomingChampionships(champs);
      setUpcomingBjjEvents(bjjEvents);
      setCampaigns(activeCampaigns);
      setSafetyReports(myReports);
      setCards(myCards);
      setFederationLinks(myLinks);
      setCrowdSummary(summary ?? null);
      setWomenGroups(await listWomenSupportGroups(50));
      setWorkspaceAcademyId(String(myOwnedAcademies[0]?.id ?? ''));
    } catch (error) {
      setMsg({ type: 'error', text: toError(error) });
    } finally {
      setLoading(false);
    }
  }

  async function onAuthSubmit(mode: 'login' | 'signup', event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setLoading(true);
    setMsg(null);
    try {
      if (mode === 'login') {
        await signIn(authEmail, authPassword);
      } else {
        await signUp(authEmail, authPassword);
      }
      await loadAuthUser();
      setMsg({ type: 'ok', text: mode === 'login' ? 'Sesion iniciada.' : 'Cuenta creada. Revisa tu email.' });
    } catch (error) {
      setMsg({ type: 'error', text: toError(error) });
    } finally {
      setLoading(false);
    }
  }

  async function onSignOut() {
    setLoading(true);
    try {
      await signOut();
      setUserEmail(null);
      setMsg({ type: 'ok', text: 'Sesion cerrada.' });
    } catch (error) {
      setMsg({ type: 'error', text: toError(error) });
    } finally {
      setLoading(false);
    }
  }

  function onSaveRuntimeConfig(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    saveRuntimeSupabaseConfig(cfgUrl, cfgKey);
    const nextConfigured = hasSupabaseConfigured();
    setConfigured(nextConfigured);
    if (nextConfigured) {
      setShowConfig(false);
    }
    setMsg({ type: 'ok', text: 'Configuracion Supabase guardada. Puedes iniciar sesion.' });
  }

  function onClearRuntimeConfig() {
    clearRuntimeSupabaseConfig();
    setConfigured(hasSupabaseConfigured());
    setUserEmail(null);
    setMsg({ type: 'ok', text: 'Configuracion runtime eliminada.' });
  }

  async function onBootstrapWorkspace() {
    setLoading(true);
    setMsg(null);
    try {
      const row = (await bootstrapMyPortalWorkspace()) as Record<string, unknown> | null;
      if (row?.academy_id) {
        setWorkspaceAcademyId(String(row.academy_id));
      }
      await loadDashboard();
      setMsg({ type: 'ok', text: 'Workspace base creado. Ya puedes usar todos los modulos.' });
    } catch (error) {
      setMsg({ type: 'error', text: toError(error) });
    } finally {
      setLoading(false);
    }
  }

  const content = useMemo(() => {
    if (!isAuthenticated) return null;
    switch (activeTab) {
      case 'overview':
        return (
          <div className="grid">
            <Stat title="Academias activas" value={String(academiesCount)} />
            <Stat title="Eventos proximos" value={String(upcomingEventsCount)} />
            <Stat title="Campanas activas" value={String(activeCampaignsCount)} />
            <Stat title="Casos safety abiertos" value={String(mySafetyOpenCount)} />
            <Panel title="Mi perfil">
              <pre>{JSON.stringify(profile ?? {}, null, 2)}</pre>
            </Panel>
          </div>
        );
      case 'classes':
        return (
          <ClassesModule
            academyId={workspaceAcademyId}
            sessions={classSessions}
            onActionDone={loadDashboard}
            setMsg={setMsg}
          />
        );
      case 'events':
        return <EventsModule championships={upcomingChampionships} events={upcomingBjjEvents} />;
      case 'crowdfunding':
        return (
          <CrowdfundingModule
            campaigns={campaigns}
            summary={crowdSummary}
            onActionDone={loadDashboard}
            setMsg={setMsg}
          />
        );
      case 'safety':
        return (
          <SafetyModule
            academyId={workspaceAcademyId}
            reports={safetyReports}
            groups={womenGroups}
            onActionDone={loadDashboard}
            setMsg={setMsg}
          />
        );
      case 'school_os':
        return (
          <SchoolOSModule
            academyId={workspaceAcademyId}
            summary={schoolSummary}
            setSummary={setSchoolSummary}
            onActionDone={loadDashboard}
            setMsg={setMsg}
          />
        );
      case 'federation_cards':
        return (
          <FederationCardsModule
            cards={cards}
            links={federationLinks}
            onActionDone={loadDashboard}
            setMsg={setMsg}
          />
        );
      default:
        return null;
    }
  }, [
    activeTab,
    isAuthenticated,
    academiesCount,
    upcomingEventsCount,
    activeCampaignsCount,
    mySafetyOpenCount,
    profile,
    classSessions,
    upcomingChampionships,
    upcomingBjjEvents,
    campaigns,
    crowdSummary,
    safetyReports,
    womenGroups,
    schoolSummary,
    cards,
    federationLinks,
    workspaceAcademyId,
  ]);

  return (
    <div className={`app-shell ${kidsMode ? 'kids-mode' : ''}`}>
      <div className="bg-orb orb-a" />
      <div className="bg-orb orb-b" />
      <header className="topbar">
        <div className="hero-copy">
          <h1>BJJ Pocket Portal</h1>
          <p>Operacion integral: academias, eventos, seguridad, crowdfunding y School OS.</p>
          <div className="hero-chips">
            <span>Misiones diarias</span>
            <span>Cartas coleccionables</span>
            <span>Progreso real en tatami</span>
          </div>
          <div className="mission-track" aria-label="Progreso de mision">
            <div className="mission-fill" style={{ width: `${missionProgress}%` }} />
          </div>
          <small className="mission-meta">Nivel portal: {missionProgress}% operativo</small>
        </div>
        <div className="topbar-actions">
          {userEmail ? <span className="badge">{userEmail}</span> : <span className="badge off">Sin sesion</span>}
          <button type="button" className={kidsMode ? 'btn-kids active' : 'btn-kids'} onClick={() => setKidsMode((v) => !v)}>
            {kidsMode ? 'Kids ON' : 'Kids OFF'}
          </button>
          <button type="button" className="btn-ghost" onClick={() => setShowConfig((v) => !v)}>
            {showConfig ? 'Ocultar config' : 'Config'}
          </button>
          {userEmail && (
            <>
              <button onClick={() => void onBootstrapWorkspace()} disabled={loading}>
                Bootstrap base
              </button>
              <button onClick={() => void loadDashboard()} disabled={loading}>
                Sincronizar
              </button>
              <button onClick={() => void onSignOut()} disabled={loading}>
                Cerrar sesion
              </button>
            </>
          )}
        </div>
      </header>

      {!configured && (
        <section className="alert error">
          Configura Supabase para activar el portal.
        </section>
      )}
      {msg && <section className={`alert ${msg.type}`}>{msg.text}</section>}

      {(showConfig || !configured) && (
        <section className="auth-grid">
          <Panel title="Configurar Supabase (runtime)">
            <form className="form-grid" onSubmit={onSaveRuntimeConfig}>
              <input
                placeholder="https://xxxxx.supabase.co"
                value={cfgUrl}
                onChange={(e) => setCfgUrl(e.target.value)}
                required
              />
              <textarea
                placeholder="anon key"
                value={cfgKey}
                onChange={(e) => setCfgKey(e.target.value)}
                rows={3}
                required
              />
              <button type="submit">Guardar configuracion</button>
              <button type="button" className="btn-ghost" onClick={onClearRuntimeConfig}>
                Limpiar configuracion
              </button>
            </form>
          </Panel>
        </section>
      )}

      {configured && !isAuthenticated ? (
        <section className="auth-grid">
          <Panel title="Acceso de usuario">
            <div className="mode-switch">
              <button
                type="button"
                className={authMode === 'login' ? 'mode-btn active' : 'mode-btn'}
                onClick={() => setAuthMode('login')}
              >
                Entrar
              </button>
              <button
                type="button"
                className={authMode === 'signup' ? 'mode-btn active' : 'mode-btn'}
                onClick={() => setAuthMode('signup')}
              >
                Crear cuenta
              </button>
            </div>
            <form onSubmit={(e) => void onAuthSubmit(authMode, e)} className="form-grid">
              <input
                placeholder="email"
                type="email"
                value={authEmail}
                onChange={(e) => setAuthEmail(e.target.value)}
                required
              />
              <input
                placeholder="password"
                type="password"
                value={authPassword}
                onChange={(e) => setAuthPassword(e.target.value)}
                required
              />
              <button type="submit" disabled={loading}>
                {authMode === 'login' ? 'Entrar' : 'Crear cuenta'}
              </button>
            </form>
            <p className="muted">
              {authMode === 'login'
                ? 'Accede para seguir misiones, rankings y progreso.'
                : 'Crea tu cuenta y empieza con tu primer objetivo.'}
            </p>
          </Panel>
        </section>
      ) : configured ? (
        <main className="main-layout">
          <aside className="sidebar">
            {visibleTabs.map((tab) => (
              <button
                key={tab.id}
                className={`tab-btn tab-${tab.id} ${activeTab === tab.id ? 'active' : ''}`}
                onClick={() => setActiveTab(tab.id)}
              >
                <span>{tab.label}</span>
                <small>{tab.hint}</small>
                <em>{tab.tag}</em>
              </button>
            ))}
          </aside>
          <section className="content">{content}</section>
        </main>
      ) : null}
    </div>
  );
}

function ClassesModule({
  academyId,
  sessions,
  onActionDone,
  setMsg,
}: {
  academyId: string;
  sessions: Array<Record<string, unknown>>;
  onActionDone: () => Promise<void>;
  setMsg: (v: Msg) => void;
}) {
  async function onCreate(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const fd = new FormData(event.currentTarget);
    try {
      await createClassSession({
        academyId: String(fd.get('academy_id')),
        title: String(fd.get('title')),
        classType: String(fd.get('class_type')),
        startsAt: String(fd.get('starts_at')),
        endsAt: String(fd.get('ends_at')),
        capacity: Number(fd.get('capacity') || 30),
      });
      setMsg({ type: 'ok', text: 'Sesion creada.' });
      event.currentTarget.reset();
      await onActionDone();
    } catch (error) {
      setMsg({ type: 'error', text: toError(error) });
    }
  }
  return (
    <div className="grid">
      <Panel title="Crear sesion de clase">
        <form className="form-grid" onSubmit={onCreate}>
          <input name="academy_id" placeholder="academy_id" required defaultValue={academyId} />
          <input name="title" placeholder="Titulo" required />
          <select name="class_type" defaultValue="gi">
            <option value="gi">gi</option>
            <option value="nogi">nogi</option>
            <option value="drills">drills</option>
            <option value="competition_class">competition_class</option>
          </select>
          <input name="starts_at" type="datetime-local" required />
          <input name="ends_at" type="datetime-local" required />
          <input name="capacity" type="number" min={1} defaultValue={30} />
          <button type="submit">Crear</button>
        </form>
      </Panel>
      <Panel title="Sesiones programadas">
        <TableLike data={sessions} />
      </Panel>
    </div>
  );
}

function EventsModule({
  championships,
  events,
}: {
  championships: Array<Record<string, unknown>>;
  events: Array<Record<string, unknown>>;
}) {
  return (
    <div className="grid">
      <Panel title="Campeonatos proximos">
        <TableLike data={championships} />
      </Panel>
      <Panel title="Eventos BJJ proximos">
        <TableLike data={events} />
      </Panel>
    </div>
  );
}

function CrowdfundingModule({
  campaigns,
  summary,
  onActionDone,
  setMsg,
}: {
  campaigns: Array<Record<string, unknown>>;
  summary: Record<string, unknown> | null;
  onActionDone: () => Promise<void>;
  setMsg: (v: Msg) => void;
}) {
  async function onCreate(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const fd = new FormData(event.currentTarget);
    try {
      await createCrowdfundingCampaign({
        title: String(fd.get('title')),
        goalAmountCents: Number(fd.get('goal_amount_cents')),
        city: String(fd.get('city') || ''),
        country: String(fd.get('country') || 'US'),
        story: String(fd.get('story') || ''),
      });
      setMsg({ type: 'ok', text: 'Campana creada.' });
      event.currentTarget.reset();
      await onActionDone();
    } catch (error) {
      setMsg({ type: 'error', text: toError(error) });
    }
  }

  async function onContribute(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const fd = new FormData(event.currentTarget);
    try {
      await contributeToCampaign({
        campaignId: String(fd.get('campaign_id')),
        amountCents: Number(fd.get('amount_cents')),
        note: String(fd.get('note') || ''),
      });
      setMsg({ type: 'ok', text: 'Aporte confirmado.' });
      event.currentTarget.reset();
      await onActionDone();
    } catch (error) {
      setMsg({ type: 'error', text: toError(error) });
    }
  }

  return (
    <div className="grid">
      <Stat title="Resumen personal crowdfunding" value={summary ? JSON.stringify(summary) : '{}'} />
      <Panel title="Crear campana">
        <form className="form-grid" onSubmit={onCreate}>
          <input name="title" placeholder="Titulo" required />
          <input name="goal_amount_cents" placeholder="Meta en centimos" type="number" min={1} required />
          <input name="city" placeholder="Ciudad" />
          <input name="country" placeholder="Pais (US)" />
          <textarea name="story" placeholder="Historia de la campana" rows={4} />
          <button type="submit">Crear campana</button>
        </form>
      </Panel>
      <Panel title="Aportar a campana">
        <form className="form-grid" onSubmit={onContribute}>
          <input name="campaign_id" placeholder="campaign_id" required />
          <input name="amount_cents" placeholder="Monto en centimos" type="number" min={1} required />
          <input name="note" placeholder="Nota" />
          <button type="submit">Aportar</button>
        </form>
      </Panel>
      <Panel title="Campanas activas">
        <TableLike data={campaigns} />
      </Panel>
    </div>
  );
}

function SafetyModule({
  academyId,
  reports,
  groups,
  onActionDone,
  setMsg,
}: {
  academyId: string;
  reports: Array<Record<string, unknown>>;
  groups: Array<Record<string, unknown>>;
  onActionDone: () => Promise<void>;
  setMsg: (v: Msg) => void;
}) {
  async function onReport(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const fd = new FormData(event.currentTarget);
    try {
      await submitSafetyReport({
        incidentType: String(fd.get('incident_type')),
        description: String(fd.get('description')),
        academyId: String(fd.get('academy_id') || ''),
      });
      setMsg({ type: 'ok', text: 'Reporte enviado.' });
      event.currentTarget.reset();
      await onActionDone();
    } catch (error) {
      setMsg({ type: 'error', text: toError(error) });
    }
  }

  async function onCreateGroup(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const fd = new FormData(event.currentTarget);
    try {
      await createWomenSupportGroup({
        name: String(fd.get('name')),
        city: String(fd.get('city') || ''),
        country: String(fd.get('country') || 'US'),
        visibility: String(fd.get('visibility') || 'private') as 'public' | 'private',
        description: String(fd.get('description') || ''),
      });
      setMsg({ type: 'ok', text: 'Grupo creado.' });
      event.currentTarget.reset();
      await onActionDone();
    } catch (error) {
      setMsg({ type: 'error', text: toError(error) });
    }
  }

  async function onJoinGroup(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const fd = new FormData(event.currentTarget);
    try {
      await joinWomenSupportGroup(String(fd.get('group_id')));
      setMsg({ type: 'ok', text: 'Te uniste al grupo.' });
      event.currentTarget.reset();
      await onActionDone();
    } catch (error) {
      setMsg({ type: 'error', text: toError(error) });
    }
  }

  return (
    <div className="grid">
      <Panel title="Reporte antiacoso/seguridad">
        <form className="form-grid" onSubmit={onReport}>
          <select name="incident_type" defaultValue="harassment">
            <option value="harassment">harassment</option>
            <option value="sexual_harassment">sexual_harassment</option>
            <option value="sexual_assault">sexual_assault</option>
            <option value="stalking">stalking</option>
            <option value="violence">violence</option>
            <option value="discrimination">discrimination</option>
            <option value="other">other</option>
          </select>
          <textarea name="description" placeholder="Descripcion del incidente" rows={4} required />
          <input name="academy_id" placeholder="academy_id (opcional)" defaultValue={academyId} />
          <button type="submit">Enviar reporte</button>
        </form>
      </Panel>
      <Panel title="Crear grupo femenino">
        <form className="form-grid" onSubmit={onCreateGroup}>
          <input name="name" placeholder="Nombre del grupo" required />
          <input name="city" placeholder="Ciudad" />
          <input name="country" placeholder="Pais (US)" />
          <select name="visibility" defaultValue="private">
            <option value="private">private</option>
            <option value="public">public</option>
          </select>
          <textarea name="description" placeholder="Descripcion" rows={3} />
          <button type="submit">Crear grupo</button>
        </form>
      </Panel>
      <Panel title="Unirse a grupo por ID">
        <form className="form-grid" onSubmit={onJoinGroup}>
          <input name="group_id" placeholder="group_id" required />
          <button type="submit">Unirme</button>
        </form>
      </Panel>
      <Panel title="Mis reportes">
        <TableLike data={reports} />
      </Panel>
      <Panel title="Grupos visibles">
        <TableLike data={groups} />
      </Panel>
    </div>
  );
}

function SchoolOSModule({
  academyId,
  summary,
  setSummary,
  onActionDone,
  setMsg,
}: {
  academyId: string;
  summary: Record<string, unknown> | null;
  setSummary: (v: Record<string, unknown> | null) => void;
  onActionDone: () => Promise<void>;
  setMsg: (v: Msg) => void;
}) {
  async function onLoadSummary(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const fd = new FormData(event.currentTarget);
    try {
      const data = await schoolBusinessDashboardSummary(String(fd.get('academy_id')), Number(fd.get('days') || 30));
      setSummary((data as Record<string, unknown>) ?? null);
      setMsg({ type: 'ok', text: 'Dashboard School OS cargado.' });
    } catch (error) {
      setMsg({ type: 'error', text: toError(error) });
    }
  }

  async function onPlan(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const fd = new FormData(event.currentTarget);
    try {
      await upsertAcademyBusinessPlan({
        academyId: String(fd.get('academy_id')),
        planTier: String(fd.get('plan_tier')) as 'free' | 'school_os_lite' | 'school_os_pro',
        status: String(fd.get('status')) as 'trialing' | 'active' | 'past_due' | 'cancelled',
        monthlyPriceCents: Number(fd.get('monthly_price_cents') || 9900),
        maxActiveStudents: Number(fd.get('max_active_students') || 200),
      });
      setMsg({ type: 'ok', text: 'Plan School OS actualizado.' });
      event.currentTarget.reset();
      await onActionDone();
    } catch (error) {
      setMsg({ type: 'error', text: toError(error) });
    }
  }

  async function onEnrollment(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const fd = new FormData(event.currentTarget);
    try {
      await upsertAcademyStudentEnrollment({
        academyId: String(fd.get('academy_id')),
        studentUserId: String(fd.get('student_user_id')),
        status: String(fd.get('status')) as 'active' | 'paused' | 'inactive',
        monthlyFeeCents: Number(fd.get('monthly_fee_cents') || 0),
        note: String(fd.get('note') || ''),
      });
      setMsg({ type: 'ok', text: 'Alumno actualizado en School OS.' });
      event.currentTarget.reset();
      await onActionDone();
    } catch (error) {
      setMsg({ type: 'error', text: toError(error) });
    }
  }

  async function onFinance(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const fd = new FormData(event.currentTarget);
    try {
      await recordSchoolFinanceEntry({
        academyId: String(fd.get('academy_id')),
        entryType: String(fd.get('entry_type')) as 'income' | 'expense',
        category: String(fd.get('category')) as
          | 'membership'
          | 'private_class'
          | 'dropin'
          | 'product_sale'
          | 'service_sale'
          | 'payroll'
          | 'rent'
          | 'utilities'
          | 'equipment'
          | 'tax'
          | 'other',
        amountCents: Number(fd.get('amount_cents')),
        description: String(fd.get('description') || ''),
      });
      setMsg({ type: 'ok', text: 'Entrada financiera registrada.' });
      event.currentTarget.reset();
      await onActionDone();
    } catch (error) {
      setMsg({ type: 'error', text: toError(error) });
    }
  }

  return (
    <div className="grid">
      <Panel title="Dashboard School OS">
        <form className="form-grid" onSubmit={onLoadSummary}>
          <input name="academy_id" placeholder="academy_id" required defaultValue={academyId} />
          <input name="days" type="number" min={1} max={365} defaultValue={30} />
          <button type="submit">Cargar dashboard</button>
        </form>
        <pre>{JSON.stringify(summary ?? {}, null, 2)}</pre>
      </Panel>
      <Panel title="Plan de academia">
        <form className="form-grid" onSubmit={onPlan}>
          <input name="academy_id" placeholder="academy_id" required defaultValue={academyId} />
          <select name="plan_tier" defaultValue="school_os_lite">
            <option value="free">free</option>
            <option value="school_os_lite">school_os_lite</option>
            <option value="school_os_pro">school_os_pro</option>
          </select>
          <select name="status" defaultValue="trialing">
            <option value="trialing">trialing</option>
            <option value="active">active</option>
            <option value="past_due">past_due</option>
            <option value="cancelled">cancelled</option>
          </select>
          <input name="monthly_price_cents" type="number" min={0} defaultValue={9900} />
          <input name="max_active_students" type="number" min={1} defaultValue={200} />
          <button type="submit">Guardar plan</button>
        </form>
      </Panel>
      <Panel title="Gestion de alumno">
        <form className="form-grid" onSubmit={onEnrollment}>
          <input name="academy_id" placeholder="academy_id" required defaultValue={academyId} />
          <input name="student_user_id" placeholder="student_user_id" required />
          <select name="status" defaultValue="active">
            <option value="active">active</option>
            <option value="paused">paused</option>
            <option value="inactive">inactive</option>
          </select>
          <input name="monthly_fee_cents" type="number" min={0} placeholder="mensualidad centimos" />
          <input name="note" placeholder="nota" />
          <button type="submit">Guardar alumno</button>
        </form>
      </Panel>
      <Panel title="Entrada financiera">
        <form className="form-grid" onSubmit={onFinance}>
          <input name="academy_id" placeholder="academy_id" required defaultValue={academyId} />
          <select name="entry_type" defaultValue="income">
            <option value="income">income</option>
            <option value="expense">expense</option>
          </select>
          <select name="category" defaultValue="membership">
            <option value="membership">membership</option>
            <option value="private_class">private_class</option>
            <option value="dropin">dropin</option>
            <option value="product_sale">product_sale</option>
            <option value="service_sale">service_sale</option>
            <option value="payroll">payroll</option>
            <option value="rent">rent</option>
            <option value="utilities">utilities</option>
            <option value="equipment">equipment</option>
            <option value="tax">tax</option>
            <option value="other">other</option>
          </select>
          <input name="amount_cents" type="number" min={1} required />
          <input name="description" placeholder="descripcion" />
          <button type="submit">Registrar</button>
        </form>
      </Panel>
    </div>
  );
}

function FederationCardsModule({
  cards,
  links,
  onActionDone,
  setMsg,
}: {
  cards: Array<Record<string, unknown>>;
  links: Array<Record<string, unknown>>;
  onActionDone: () => Promise<void>;
  setMsg: (v: Msg) => void;
}) {
  async function onSync(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const fd = new FormData(event.currentTarget);
    try {
      await syncFederationByMember({
        federationCode: String(fd.get('federation_code')),
        externalMemberId: String(fd.get('external_member_id')),
      });
      setMsg({ type: 'ok', text: 'Sync federativo completado.' });
      event.currentTarget.reset();
      await onActionDone();
    } catch (error) {
      setMsg({ type: 'error', text: toError(error) });
    }
  }

  async function onProfile(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const fd = new FormData(event.currentTarget);
    try {
      await upsertMyProfile({
        displayName: String(fd.get('display_name')),
        belt: String(fd.get('belt')) as 'white' | 'blue' | 'purple' | 'brown' | 'black',
        city: String(fd.get('city') || ''),
        country: String(fd.get('country') || 'US'),
      });
      setMsg({ type: 'ok', text: 'Perfil actualizado.' });
      event.currentTarget.reset();
      await onActionDone();
    } catch (error) {
      setMsg({ type: 'error', text: toError(error) });
    }
  }

  return (
    <div className="grid">
      <Panel title="Sync federativo por member ID">
        <form className="form-grid" onSubmit={onSync}>
          <input name="federation_code" placeholder="IBJJF / AJP / CBJJ" required />
          <input name="external_member_id" placeholder="member_id" required />
          <button type="submit">Sincronizar</button>
        </form>
      </Panel>
      <Panel title="Actualizar perfil">
        <form className="form-grid" onSubmit={onProfile}>
          <input name="display_name" placeholder="Nombre visible" required />
          <select name="belt" defaultValue="white">
            <option value="white">white</option>
            <option value="blue">blue</option>
            <option value="purple">purple</option>
            <option value="brown">brown</option>
            <option value="black">black</option>
          </select>
          <input name="city" placeholder="Ciudad" />
          <input name="country" placeholder="US" />
          <button type="submit">Guardar perfil</button>
        </form>
      </Panel>
      <Panel title="Enlaces federativos">
        <TableLike data={links} />
      </Panel>
      <Panel title="Cartas coleccionables">
        <TableLike data={cards} />
      </Panel>
    </div>
  );
}

function Stat({ title, value }: { title: string; value: string }) {
  return (
    <article className="stat">
      <h3>{title}</h3>
      <p>{value}</p>
    </article>
  );
}

function Panel({ title, children }: { title: string; children: React.ReactNode }) {
  return (
    <article className="panel">
      <h2>{title}</h2>
      <div className="panel-body">{children}</div>
    </article>
  );
}

function TableLike({ data }: { data: Array<Record<string, unknown>> }) {
  if (data.length === 0) return <p className="muted">Sin datos.</p>;
  return (
    <div className="table-like">
      {data.map((item, idx) => (
        <pre key={idx}>{JSON.stringify(item, null, 2)}</pre>
      ))}
    </div>
  );
}

function toError(error: unknown) {
  if (error && typeof error === 'object' && 'message' in error) {
    return String((error as { message?: string }).message ?? 'Error desconocido');
  }
  return 'Error desconocido';
}
