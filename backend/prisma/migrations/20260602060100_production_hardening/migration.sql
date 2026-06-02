-- Production hardening migration
-- Applied: 2026-06-02 | Refs: Prompt 13

-- BLOQUE A: RLS en 8 tablas del schema expandido
ALTER TABLE "Application"   ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Company"       ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Employee"      ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Interview"     ENABLE ROW LEVEL SECURITY;
ALTER TABLE "InterviewFlow" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "InterviewStep" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "InterviewType" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Position"      ENABLE ROW LEVEL SECURITY;

-- BLOQUE B: CHECK constraints de integridad de rango
ALTER TABLE "Position"
  ADD CONSTRAINT "Position_salary_range_check"
  CHECK ("salaryMin" IS NULL OR "salaryMax" IS NULL OR "salaryMin" <= "salaryMax");

ALTER TABLE "Interview"
  ADD CONSTRAINT "Interview_score_range_check"
  CHECK ("score" IS NULL OR ("score" >= 0 AND "score" <= 100));

-- BLOQUE C: Índice parcial para job board público
CREATE INDEX "Position_deadline_visible_idx"
  ON "Position"("applicationDeadline")
  WHERE "isVisible" = true AND "status" = 'published'::position_status;
