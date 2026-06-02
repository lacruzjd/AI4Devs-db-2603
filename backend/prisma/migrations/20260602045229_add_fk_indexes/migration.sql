-- CreateIndex
CREATE INDEX "Education_candidateId_idx" ON "Education"("candidateId");

-- CreateIndex
CREATE INDEX "Education_candidateId_startDate_endDate_idx" ON "Education"("candidateId", "startDate", "endDate");

-- CreateIndex
CREATE INDEX "Resume_candidateId_idx" ON "Resume"("candidateId");

-- CreateIndex
CREATE INDEX "WorkExperience_candidateId_idx" ON "WorkExperience"("candidateId");

-- CreateIndex
CREATE INDEX "WorkExperience_candidateId_startDate_endDate_idx" ON "WorkExperience"("candidateId", "startDate", "endDate");
