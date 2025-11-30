Select * 
From PortfolioProject..CovidDeaths
Where continent is not null
Order by 3, 4 

--Select * 
--From PortfolioProject..CovidVaccinations
--Order by 3, 4

-- Select Data to be usedd 

Select location, date, total_cases, new_cases, total_deaths,population 
From PortfolioProject..CovidDeaths
Order by 1,2

-- Looking at Total cases Vs Total Deaths 
-- Show likelihood of dying if you contract covid

Select location, date, total_cases, total_deaths,(Total_Deaths / Total_cases)*100 as DeathPercentage
From PortfolioProject..CovidDeaths
Where location like '%states%'
and continent is not null
Order by 1,2

--Looking at the total cases Vs the population
-- Shows what percentage of the population got covid 

Select location, date, population, total_cases, (total_cases / population)*100 as PercentPopulationInfected
From PortfolioProject..CovidDeaths
--Where location like '%states%'
Where continent is not null
Order by 1,2

-- Looking at Countries With highest infection rates compare to population 

Select location, population, Max(total_cases)as HighrstInfectionCount, max((total_cases / population))*100 as PercentPopulationInfected
From PortfolioProject..CovidDeaths
--Where location like '%states%'
Where continent is not null
Group by Location, Population
Order by PercentPopulationInfected desc

-- Showing The Countries with the Highest Death Count per Population

Select location, Max (cast (total_deaths as int)) as TotalDeathCount 
From PortfolioProject..CovidDeaths
--Where location like '%states%'
Where continent is not null
Group by Location
Order by  TotalDeathCount desc

--LETS BREAK THINGS OUT BY CONTINENT 

-- Showing the Continents with the highest Death Count 

Select continent, Max (cast (total_deaths as int)) as TotalDeathCount 
From PortfolioProject..CovidDeaths
--Where location like '%states%'
Where continent is not null
Group by continent
Order by  TotalDeathCount desc

--GOBAL NUMBERS

Select date, SUM (new_cases) as Total_cases, SUM (Cast(new_deaths as int))as Total_deaths, SUM (Cast(new_deaths as int))/SUM (new_cases)* 100  as DeathPercentage
From PortfolioProject..CovidDeaths
--Where location like '%states%'
Where continent is not null
Group by date 
Order by 1,2

--TOTAL CASES AND TOTAL DEATH INTHE WORLD 

Select  SUM (new_cases) as Total_cases, SUM (Cast(new_deaths as int))as Total_deaths, SUM (Cast(new_deaths as int))/SUM (new_cases)* 100  as DeathPercentage
From PortfolioProject..CovidDeaths
--Where location like '%states%'
Where continent is not null
--Group by date 
Order by 1,2

--Looking at the Total Population Vs Vaccinations

Select dea.continent, dea.location, dea.date, dea. population, vac.new_vaccinations,
sum (convert(int,vac.new_vaccinations)) OVER (Partition by dea.Location Order by  dea.location, dea.date ) as RollingPeopleVaccinated 
From PortfolioProject..CovidDeaths dea
Join PortfolioProject..CovidVaccinations vac
	on dea.location = vac.location
	and dea.date = vac.date
	Where dea.date is not null
order by 2, 3

--USE CTE

WITH PopvsVac (Continent, Location, Date, Population, New_Vaccinations, RollingPeopleVaccinated) AS
(
    SELECT 
        dea.continent, 
        dea.location, 
        dea.date, 
        dea.population, 
        vac.new_vaccinations,
        SUM(CONVERT(int, vac.new_vaccinations)) 
            OVER (PARTITION BY dea.location ORDER BY dea.date) AS RollingPeopleVaccinated
    FROM PortfolioProject..CovidDeaths dea
    JOIN PortfolioProject..CovidVaccinations vac
        ON dea.location = vac.location
        AND dea.date = vac.date
    WHERE dea.continent IS NOT NULL
)
-- Order the result HERE instead of inside the CTE
SELECT *, (RollingPeopleVaccinated/Population)*100
FROM PopvsVac
ORDER BY Location, Date;


--TEMP TABLE
DROP TABLE if exists #PercentPopulationVaccinated
CREATE TABLE #PercentPopulationVaccinated
(
    Continent nvarchar(255),
    Location nvarchar(255),
    Date datetime, 
    Population numeric,
    New_vaccinations numeric, 
    RollingPeopleVaccinated numeric
)

INSERT INTO #PercentPopulationVaccinated   --table name added
SELECT 
        dea.continent, 
        dea.location, 
        dea.date, 
        dea.population, 
        vac.new_vaccinations,
        SUM(CONVERT(int, vac.new_vaccinations)) 
            OVER (PARTITION BY dea.location ORDER BY dea.date) AS RollingPeopleVaccinated
FROM PortfolioProject..CovidDeaths dea
JOIN PortfolioProject..CovidVaccinations vac
    ON dea.location = vac.location
    AND dea.date = vac.date
WHERE dea.continent IS NOT NULL
--RDER BY 2,3 

SELECT *, 
       (RollingPeopleVaccinated / Population) * 100  -- safer numeric calc
FROM #PercentPopulationVaccinated;

--CREATING VIEW TO STORE DATA FOR LATER VISIALISATION

CREATE VIEW PercentPopulationVaccinated AS
SELECT 
        dea.continent, 
        dea.location, 
        dea.date, 
        dea.population, 
        vac.new_vaccinations,
        SUM(CONVERT(int, vac.new_vaccinations)) 
            OVER (PARTITION BY dea.location ORDER BY dea.date) AS RollingPeopleVaccinated
FROM PortfolioProject..CovidDeaths dea
JOIN PortfolioProject..CovidVaccinations vac
    ON dea.location = vac.location
    AND dea.date = vac.date
WHERE dea.continent IS NOT NULL
--RDER BY 2,3 

SELECT *
FROM PercentPopulationVaccinated