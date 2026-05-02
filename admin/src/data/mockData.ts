// mockData.ts
export const MOCK_STATS = {
  activeUsers: 14205,
  revenue: 85400,
  completionRate: 68,
  activityData: [
    { name: "Lun", users: 4000, revenue: 2400 },
    { name: "Mar", users: 3000, revenue: 1398 },
    { name: "Mer", users: 2000, revenue: 9800 },
    { name: "Jeu", users: 2780, revenue: 3908 },
    { name: "Ven", users: 1890, revenue: 4800 },
    { name: "Sam", users: 2390, revenue: 3800 },
    { name: "Dim", users: 3490, revenue: 4300 },
  ],
};

export const MOCK_SECTIONS = [
  {
    id: "s1",
    title: "Section 1 : Le Commencement",
    lessons: [
      { id: "l1", title: "Bases", type: "lesson" },
      { id: "l2", title: "Animaux", type: "lesson" },
      { id: "l3", title: "Checkpoint Intro", type: "checkpoint" },
    ],
  },
  {
    id: "s2",
    title: "Section 2 : La Vie Quotidienne",
    lessons: [
      { id: "l4", title: "Nourriture", type: "lesson" },
      { id: "l5", title: "Rencontres", type: "lesson" },
    ],
  },
];

export const MOCK_USERS = [
  { id: 1, name: "Alice Dupont", plan: "Pro", xp: 12500, streak: 45, diamonds: 150, hearts: 5 },
  { id: 2, name: "Bob Martin", plan: "Gratuit", xp: 3200, streak: 3, diamonds: 20, hearts: 5 },
  { id: 3, name: "Claire Lemaire", plan: "Pro", xp: 45000, streak: 120, diamonds: 800, hearts: 5 },
  { id: 4, name: "David Bernard", plan: "Gratuit", xp: 800, streak: 1, diamonds: 0, hearts: 2 },
];
