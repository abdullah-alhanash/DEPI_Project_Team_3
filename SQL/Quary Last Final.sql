If DB_ID('EgyptMortalityRaw') Is Null
    Create Database EgyptMortalityRaw;
use EgyptMortalityRaw;

===Validation=====
select count(*) as TotalRows, count(Distinct Record_ID) as UniqueIDs,
       sum(CAST(Died_Within_12_Months as INT)) as Deaths from dbo.EgyptMortalityRaw;

---Create Lookups Tables--
            --1.GOVERNORATE
Create Table dbo.Governorates( Governorate_ID INT Identity(1,1) Primary Key,
                                Governorate_Name Varchar(50) NOT NULL Unique);

            --2.Age_Groups
Create Table dbo.Age_Groups(Age_Group_ID INT identity(1,1) Primary Key, 
                Age_Group_Name Varchar(50) NOT NULL Unique, Min_Age INT NOT NULL, Max_Age INT NOT NULL);

            --3.Education_levels
Create Table dbo.Education_Levels( Education_Level_ID INT identity(1,1) Primary Key,
                Education_Level_Name Varchar(50) NOT NULL Unique);

            --4.Insurance_Types
Create Table dbo.Insurance_Types( Insurance_ID INT identity(1,1) Primary Key,
                Insurance_Name Varchar(50) NOT NULL Unique);

            --5.Healthcare_Access
Create Table dbo.Healthcare_Access( Access_ID INT identity(1,1) Primary Key,
                                    Access_Name Varchar(50) NOT NULL Unique);

            --6.Conditions
Create Table dbo.Conditions( Condition_ID INT identity(1,1) Primary Key,
                            Condition_Name Varchar(50) NOT NULL Unique);


                     ===============/Patients (Main_Table)/===============

Create Table dbo.Patients(
    Record_ID Varchar(10) NOT NULL,
    Baseline_Year INT NOT NULL,
    Governorate_ID INT NOT NULL,
    Residence Varchar(10) NOT NULL,
    Age INT NOT NULL,
    Age_Group_ID INT NOT NULL,
    Sex Varchar(10) NOT NULL,
    Income_Quintile INT NOT NULL,
    Education_Level_ID INT NOT NULL,
    Insurance_ID INT NOT NULL,
    Distance_To_Healthcare_KM Decimal(5,2) NOT NULL,
    Access_ID INT NOT NULL,
    Current_Smoker BIT NOT NULL,
    Physical_Inactivity BIT NOT NULL,
    BMI Decimal(5,2) NOT NULL,
    Obesity BIT NOT NULL,
    Healthcare_Visits_Year INT NOT NULL,
    Main_Condition_ID INT NOT NULL,
    Died_Within_12_Months BIT NOT NULL,

 Constraint PK_Patients Primary Key(Record_ID),

 Constraint FK_Patients_Gorvernorates Foreign Key (Governorate_ID) References dbo.Governorates(Governorate_ID),
 Constraint FK_Patients_AgeGroups Foreign Key (Age_Group_ID) References dbo.Age_Groups(Age_Group_ID),
 Constraint FK_Patients_Education Foreign Key (Education_Level_ID) References dbo.Education_Levels(Education_level_ID),
 Constraint FK_Patients_Insurance Foreign Key (Insurance_ID) References dbo.Insurance_Types(Insurance_ID),
 Constraint FK_Patients_Access Foreign Key (Access_ID) References dbo.Healthcare_Access(Access_ID),
 Constraint FK_Patients_Conditions Foreign Key (Main_Condition_ID) References dbo.Conditions(Condition_ID),

 Constraint CK_Patients_Sex Check (Sex IN ('male','female')),
 Constraint CK_Patients_Residence Check (Residence IN ('urban','rural')),
 Constraint CK_Patients_Age Check (Age Between 0 AND 200),
 Constraint CK_Patients_Income Check (Income_Quintile Between 1 AND 5),
 Constraint CK_Patients_BMI Check (BMI>0),
 Constraint CK_Patients_Distance Check (Distance_To_Healthcare_KM >=0),
 Constraint CK_Patients_Year Check (Baseline_Year Between 2018 AND 2024));


             ----=//Patient_Conditions (Main_Table)//=-----
Create Table dbo.Patient_Conditions (Record_ID Varchar(10) NOT NULL,Condition_ID INT NOT NULL,

Constraint PK_Patient_Conditions Primary Key (Record_ID,Condition_ID),
Constraint FK_PC_Patients Foreign Key (Record_ID) References dbo.Patients(Record_ID),
Constraint FK_PC_Conditions Foreign Key (Condition_ID) References dbo.Conditions(Condition_ID));


         ---------=/Inserting into Lookups (Table)/=---------
Insert Into dbo.Governorates( Governorate_Name) Select Distinct Governorate From dbo.EgyptMortalityRaw;

Insert Into dbo.Age_Groups( Age_Group_Name,Min_Age,Max_Age)
Values( '18-29',18,29), ('30-44',30,44), ('45-59',45,59), ('60-74',60,74), ('75+',75,200);

Insert Into dbo.Education_Levels( Education_Level_Name) Select Distinct Education From dbo.EgyptMortalityRaw;

Insert Into dbo.Insurance_Types( Insurance_Name) Select Distinct Insurance_Type From dbo.EgyptMortalityRaw;

Insert Into dbo.Healthcare_Access( Access_Name) Select Distinct Healthcare_Access From dbo.EgyptMortalityRaw;

Insert Into dbo.Conditions( Condition_Name) Select Distinct Main_Recorded_Condition From dbo.EgyptMortalityRaw;


                   ----=//Inserting into Patient (Main_Table)//=-----

Insert Into dbo.Patients( Record_ID, Baseline_Year, Governorate_ID, Residence,
                          Age, Age_Group_ID, Sex, Income_Quintile,
                          Education_Level_ID, Insurance_ID, Distance_To_Healthcare_Km, Access_ID,
                          Current_Smoker, Physical_Inactivity, BMI, Obesity,
                          Healthcare_Visits_Year, Main_Condition_ID, Died_Within_12_Months)

Select EgyptMortalityRaw.Record_ID, EgyptMortalityRaw.Baseline_Year, Governorates.Governorate_ID, EgyptMortalityRaw.Residence,
       EgyptMortalityRaw.Age, Age_Groups.Age_Group_ID, EgyptMortalityRaw.sex, EgyptMortalityRaw.Income_Quintile,
       Education_Levels.Education_Level_ID, Insurance_Types.Insurance_ID, EgyptMortalityRaw.Distance_to_Healthcare_km, Healthcare_Access.Access_ID,
       EgyptMortalityRaw.Current_Smoker, EgyptMortalityRaw.Physical_Inactivity, EgyptMortalityRaw.BMI, EgyptMortalityRaw.Obesity,
       EgyptMortalityRaw.Healthcare_Visits_Year, Conditions.Condition_ID, EgyptMortalityRaw.Died_Within_12_Months
 From EgyptMortalityRaw
      
   Join dbo.Governorates ON Governorates.Governorate_Name= EgyptMortalityRaw.Governorate
   Join dbo.Age_Groups ON Age_Groups.Age_Group_Name= EgyptMortalityRaw.Age_Group
   Join dbo.Education_Levels ON Education_Levels.Education_Level_Name= EgyptMortalityRaw.Education
   Join dbo.Insurance_Types ON Insurance_Types.Insurance_Name= EgyptMortalityRaw.Insurance_Type
   Join dbo.Healthcare_Access ON Healthcare_Access.Access_Name= EgyptMortalityRaw.Healthcare_Access
   Join dbo.Conditions ON Conditions.Condition_Name= EgyptMortalityRaw.Main_Recorded_Condition;
Select Count(*) As PatientsRows From dbo.Patients;

                        ----=//Inserting into Patient_Conditions//=-----

Insert Into dbo.Patient_Conditions (Record_ID, Condition_ID)
Select EgyptMortalityRaw.Record_ID, Conditions.Condition_ID From dbo.EgyptMortalityRaw
Join dbo.Conditions ON Conditions.Condition_Name= 'diabetes' Where EgyptMortalityRaw.Diabetes= 1;

Insert Into dbo.Patient_Conditions (Record_ID, Condition_ID)
Select EgyptMortalityRaw.Record_ID, Conditions.Condition_ID From dbo.EgyptMortalityRaw
Join dbo.Conditions ON Conditions.Condition_Name= 'hypertension' Where EgyptMortalityRaw.Hypertension=1;

Insert Into dbo.Patient_Conditions (Record_ID, Condition_ID)
Select EgyptMortalityRaw.Record_ID, Conditions.Condition_ID From dbo.EgyptMortalityRaw
Join dbo.Conditions ON Conditions.Condition_Name= 'cardiovascular_disease' Where EgyptMortalityRaw.Cardiovascular_Disease= 1;

Insert Into dbo.Patient_Conditions (Record_ID, Condition_ID)
Select EgyptMortalityRaw.Record_ID, Conditions.Condition_ID From dbo.EgyptMortalityRaw
Join dbo.Conditions ON Conditions.Condition_Name= 'chronic_kidney_disease' Where EgyptMortalityRaw.Chronic_Kidney_Disease= 1;

Insert Into dbo.Patient_Conditions (Record_ID, Condition_ID)
Select EgyptMortalityRaw.Record_ID, Conditions.Condition_ID From dbo.EgyptMortalityRaw
Join dbo.Conditions ON Conditions.Condition_Name= 'chronic_respiratory_disease' Where EgyptMortalityRaw.Chronic_Respiratory_Disease= 1;

Insert Into dbo.Patient_Conditions (Record_ID, Condition_ID)
Select EgyptMortalityRaw.Record_ID, Conditions.Condition_ID From dbo.EgyptMortalityRaw
Join dbo.Conditions ON Conditions.Condition_Name= 'cancer' Where EgyptMortalityRaw.Cancer= 1;

Select Count(*) As ConditionRows From dbo.Patient_Conditions;

Select Conditions.Condition_Name, Count(*) As ConditionCases From dbo.Patient_Conditions
Join dbo.Conditions ON Conditions.Condition_ID= Patient_Conditions.Condition_ID
Group By Conditions.Condition_Name
Order By ConditionCases Desc;


                    ----=//Checking Integrity//=-----

SELECT COUNT(*) AS MissingInPatients
FROM dbo.EgyptMortalityRaw
LEFT JOIN dbo.Patients ON Patients.Record_ID = EgyptMortalityRaw.Record_ID
WHERE Patients.Record_ID IS NULL;

SELECT COUNT(*) AS MissingInRaw
FROM dbo.Patients
LEFT JOIN dbo.EgyptMortalityRaw ON EgyptMortalityRaw.Record_ID = Patients.Record_ID
WHERE EgyptMortalityRaw.Record_ID IS NULL;

SELECT COUNT(*) AS FlaggedWithNoBridgeRow
FROM dbo.EgyptMortalityRaw
LEFT JOIN dbo.Patient_Conditions ON Patient_Conditions.Record_ID = EgyptMortalityRaw.Record_ID
WHERE Patient_Conditions.Record_ID IS NULL
  AND (EgyptMortalityRaw.Hypertension = 1
    OR EgyptMortalityRaw.Diabetes = 1
    OR EgyptMortalityRaw.Cardiovascular_Disease = 1
    OR EgyptMortalityRaw.Chronic_Respiratory_Disease = 1
    OR EgyptMortalityRaw.Chronic_Kidney_Disease = 1
    OR EgyptMortalityRaw.Cancer = 1);

                                ------------=//Create Views//=------------

    1. View_Patient_Full

    Create View dbo.vw_Patient_Full As
    Select Patients.Record_ID, Patients.Baseline_Year, Governorates.Governorate_Name, Patients.Residence,
           Patients.Age, Age_Groups.Age_Group_Name, Patients.Sex,Patients.Income_Quintile,
           Education_Levels.Education_Level_Name, Insurance_Types.Insurance_Name, Patients.Distance_To_Healthcare_KM, Healthcare_Access.Access_Name,
           Patients.Current_Smoker, Patients.Physical_Inactivity, Patients.BMI, Patients.Obesity,
           Patients.Healthcare_Visits_Year, Conditions.Condition_Name As Main_Condition_Name, Patients.Died_Within_12_Months
           From dbo.Patients

    Join dbo.Governorates ON Governorates.Governorate_ID= Patients.Governorate_ID
    Join dbo.Age_Groups ON Age_Groups.Age_Group_ID= Patients.Age_Group_ID
    Join dbo.Education_Levels ON Education_Levels.Education_Level_ID= Patients.Education_Level_ID
    Join dbo.Insurance_Types ON Insurance_Types.Insurance_ID= Patients.Insurance_ID
    Join dbo.Healthcare_Access ON Healthcare_Access.Access_ID= Patients.Access_ID
    Join dbo.Conditions ON Conditions.Condition_ID= Patients.Main_Condition_ID;

    2.View_Patient_Condition

    Create View dbo.vw_Patient_Conditions As
    Select Patient_Conditions.Record_ID, Conditions.Condition_Name, Governorates.Governorate_Name,
           Age_Groups.Age_Group_Name, Patients.Sex, Patients.Died_Within_12_Months
           From dbo.Patient_Conditions
 
    Join dbo.Conditions ON Conditions.Condition_ID= Patient_Conditions.Condition_ID
    Join dbo.Patients ON Patients.Record_ID= Patient_Conditions.Record_ID
    Join dbo.Governorates ON Governorates.Governorate_ID = Patients.Governorate_ID
    Join dbo.Age_Groups ON Age_Groups.Age_Group_ID= Patients.Age_Group_ID;

    3.View_Mortality_By_Governorate

    Create View dbo.vw_Governorate_Mortality As Select Governorates.Governorate_Name,
                Count(*) As TotalPatients, Sum(Cast(Patients.Died_Within_12_Months As INT)) As TotalDeaths,
                Cast(Round(Sum(Cast(Patients.Died_Within_12_Months As INT)) * 100.0 / Count(*), 2) As Decimal(5,2)) As DeathRatePercent,
                Cast(Avg(Cast(Patients.Age As Decimal(5,1))) As Decimal(5,1)) As AverageAge,
                Cast(Avg(Patients.BMI) As Decimal(5,2)) As AverageBMI
                From dbo.Patients
    Join dbo.Governorates ON Governorates.Governorate_ID= Patients.Governorate_ID Group By Governorates.Governorate_Name;

    Select Count(*) As SummaryRows From dbo.vw_Patient_Full;
    Select * From dbo.vw_Governorate_Mortality Order By DeathRatePercent Desc;


                             ------------------=//KPI Queries//=------------------

1. Overall Mortality

Select Count(*) As TotalPatients,
       Sum(Cast(Died_Within_12_Months As INT)) As TotalDeaths,
       Cast(Round(Sum(Cast(Died_Within_12_Months As INT)) * 100.0 / Count(*), 2) As Decimal(5,2)) As DeathRatePercent
       From dbo.Patients;

2. Mortality Per Governorate

Select Governorate_Name, TotalPatients, TotalDeaths, DeathRatePercent
From dbo.vw_Governorate_Mortality
Order By DeathRatePercent Desc;

3. Mortality Per Aged
Select
    Age_Groups.Age_Group_Name,
    Count(*) As TotalPatients,
    Sum(Cast(Patients.Died_Within_12_Months As INT)) As TotalDeaths,
    Cast(Round(Sum(Cast(Patients.Died_Within_12_Months As INT)) * 100.0 / Count(*), 2) As Decimal(5,2)) As DeathRatePercent
From dbo.Patients
Join dbo.Age_Groups On Age_Groups.Age_Group_ID = Patients.Age_Group_ID
Group By Age_Groups.Age_Group_Name, Age_Groups.Min_Age
Order By Age_Groups.Min_Age;

4.Mortality Per Insurance Kind
Select
    Insurance_Types.Insurance_Name,
    Count(*) As TotalPatients,
    Sum(Cast(Patients.Died_Within_12_Months As INT)) As TotalDeaths,
    Cast(Round(Sum(Cast(Patients.Died_Within_12_Months As INT)) * 100.0 / Count(*), 2) As Decimal(5,2)) As DeathRatePercent
From dbo.Patients
Join dbo.Insurance_Types On Insurance_Types.Insurance_ID = Patients.Insurance_ID
Group By Insurance_Types.Insurance_Name
Order By DeathRatePercent Desc;

5.Mortality Per Health Care Access
Select
    Healthcare_Access.Access_Name,
    Count(*) As TotalPatients,
    Sum(Cast(Patients.Died_Within_12_Months As INT)) As TotalDeaths,
    Cast(Round(Sum(Cast(Patients.Died_Within_12_Months As INT)) * 100.0 / Count(*), 2) As Decimal(5,2)) As DeathRatePercent
From dbo.Patients
Join dbo.Healthcare_Access On Healthcare_Access.Access_ID = Patients.Access_ID
Group By Healthcare_Access.Access_Name
Order By DeathRatePercent Desc;

6.Mortality Per Disease
Select
    Conditions.Condition_Name,
    Count(*) As TotalCases,
    Sum(Cast(Patients.Died_Within_12_Months As INT)) As TotalDeaths,
    Cast(Round(Sum(Cast(Patients.Died_Within_12_Months As INT)) * 100.0 / Count(*), 2) As Decimal(5,2)) As DeathRatePercent
From dbo.Patient_Conditions
Join dbo.Conditions On Conditions.Condition_ID = Patient_Conditions.Condition_ID
Join dbo.Patients   On Patients.Record_ID      = Patient_Conditions.Record_ID
Group By Conditions.Condition_Name
Order By DeathRatePercent Desc;


                             ------------------=//CTE and Window Functions//=------------------

1. Governorates Ranked By Death Rate

With GovernorateStats As (
    Select
        Governorate_Name,
        Count(*) As TotalPatients,
        Sum(Cast(Died_Within_12_Months As INT)) As TotalDeaths,
        Cast(Round(Sum(Cast(Died_Within_12_Months As INT)) * 100.0 / Count(*), 2) As Decimal(5,2)) As DeathRatePercent
    From dbo.vw_Patient_Full
    Group By Governorate_Name
)
Select
    Governorate_Name, TotalPatients, TotalDeaths, DeathRatePercent,
    Rank() Over (Order By DeathRatePercent Desc) As DeathRateRank,
    Dense_Rank() Over (Order By TotalPatients Desc) As SizeRank
From GovernorateStats
Order By DeathRateRank;

2. Running Deaths By Age Group

With AgeStats As (
    Select
        Age_Groups.Age_Group_Name,
        Age_Groups.Min_Age,
        Count(*) As TotalPatients,
        Sum(Cast(Patients.Died_Within_12_Months As INT)) As TotalDeaths
    From dbo.Patients
    Join dbo.Age_Groups On Age_Groups.Age_Group_ID = Patients.Age_Group_ID
    Group By Age_Groups.Age_Group_Name, Age_Groups.Min_Age
)
Select
    Age_Group_Name, TotalPatients, TotalDeaths,
    Sum(TotalDeaths) Over (Order By Min_Age Rows Between Unbounded Preceding And Current Row) As RunningDeaths,
    Cast(Round(TotalDeaths * 100.0 / Sum(TotalDeaths) Over (), 2) As Decimal(5,2)) As ShareOfAllDeaths
From AgeStats
Order By Min_Age;

                                ------------=//Stored Procedures//=------------

    Create Procedure dbo.usp_GetGovernorateMortality
        @Governorate_Name Varchar(50) = NULL
    As
    Begin
        Set NoCount On;

        Select
            Governorate_Name,
            TotalPatients,
            TotalDeaths,
            DeathRatePercent,
            AverageAge,
            AverageBMI
        From dbo.vw_Governorate_Mortality
        Where (@Governorate_Name Is Null Or Governorate_Name = @Governorate_Name)
        Order By DeathRatePercent Desc;
    End;

    Create Procedure dbo.usp_GetConditionBurden
        @MinDeathRate Decimal(5,2) = 0
    As
    Begin
        Set NoCount On;

        Select
            Conditions.Condition_Name,
            Count(*) As TotalCases,
            Sum(Cast(Patients.Died_Within_12_Months As Int)) As TotalDeaths,
            Cast(Round(Sum(Cast(Patients.Died_Within_12_Months As Int)) * 100.0 / Count(*), 2) As Decimal(5,2)) As DeathRatePercent
        From dbo.Patient_Conditions
        Join dbo.Conditions On Conditions.Condition_ID = Patient_Conditions.Condition_ID
        Join dbo.Patients   On Patients.Record_ID      = Patient_Conditions.Record_ID
        Group By Conditions.Condition_Name
        Having Cast(Round(Sum(Cast(Patients.Died_Within_12_Months As Int)) * 100.0 / Count(*), 2) As Decimal(5,2)) >= @MinDeathRate
        Order By DeathRatePercent Desc;
    End;



                                ------------=// Star Schema Dimensions//=------------

-- 1) GOVERNORATE
Create Table dbo.Dim_Governorate(
    GovernorateKey INT Identity(1,1) Primary Key,
    Governorate_ID INT NOT NULL Unique,
    Governorate_Name Varchar(50) NOT NULL);

-- 2) Age_Groups
Create Table dbo.Dim_AgeGroup(
    AgeGroupKey INT Identity(1,1) Primary Key,
    Age_Group_ID INT NOT NULL Unique,
    Age_Group_Name Varchar(50) NOT NULL,
    Min_Age INT NOT NULL,
    Max_Age INT NOT NULL);

-- 3) Education_levels
Create Table dbo.Dim_Education(
    EducationKey INT Identity(1,1) Primary Key,
    Education_Level_ID INT NOT NULL Unique,
    Education_Level_Name Varchar(50) NOT NULL);

-- 4) Insurance_Types
Create Table dbo.Dim_Insurance(
    InsuranceKey INT Identity(1,1) Primary Key,
    Insurance_ID INT NOT NULL Unique,
    Insurance_Name Varchar(50) NOT NULL);

-- 5) Healthcare_Access
Create Table dbo.Dim_Access(
    AccessKey INT Identity(1,1) Primary Key,
    Access_ID INT NOT NULL Unique,
    Access_Name Varchar(50) NOT NULL);

-- 6) Disease
Create Table dbo.Dim_Condition(
    ConditionKey INT Identity(1,1) Primary Key,
    Condition_ID INT NOT NULL Unique,
    Condition_Name Varchar(50) NOT NULL);

-- 7) Year
Create Table dbo.Dim_Year(
    YearKey INT Primary Key,
    Baseline_Year INT NOT NULL);

-- 8) Junk Dimension
Create Table dbo.Dim_PatientProfile(
    ProfileKey INT Identity(1,1) Primary Key,
    Sex Varchar(10) NOT NULL,
    Residence Varchar(10) NOT NULL,
    Income_Quintile INT NOT NULL,
    Current_Smoker BIT NOT NULL,
    Physical_Inactivity BIT NOT NULL,
    Obesity BIT NOT NULL,
    Constraint UQ_Dim_PatientProfile Unique
        (Sex, Residence, Income_Quintile, Current_Smoker, Physical_Inactivity, Obesity));


                              ------------=//Fact Table//=------------

Create Table dbo.Fact_Mortality(
    FactKey BIGINT Identity(1,1) Primary Key,

    Record_ID Varchar(10) NOT NULL, 
    GovernorateKey INT NOT NULL,
    AgeGroupKey INT NOT NULL,
    EducationKey INT NOT NULL,
    InsuranceKey INT NOT NULL,
    AccessKey INT NOT NULL,
    ConditionKey INT NOT NULL,
    YearKey INT NOT NULL,
    ProfileKey INT NOT NULL,

    DeathCount INT NOT NULL,
    Age INT NOT NULL,
    BMI Decimal(5,2) NOT NULL,
    Distance_To_Healthcare_KM Decimal(5,2) NOT NULL,
    Healthcare_Visits_Year INT NOT NULL,

    Constraint FK_Fact_Governorate Foreign Key (GovernorateKey) References dbo.Dim_Governorate(GovernorateKey),
    Constraint FK_Fact_AgeGroup    Foreign Key (AgeGroupKey)    References dbo.Dim_AgeGroup(AgeGroupKey),
    Constraint FK_Fact_Education   Foreign Key (EducationKey)   References dbo.Dim_Education(EducationKey),
    Constraint FK_Fact_Insurance   Foreign Key (InsuranceKey)   References dbo.Dim_Insurance(InsuranceKey),
    Constraint FK_Fact_Access      Foreign Key (AccessKey)      References dbo.Dim_Access(AccessKey),
    Constraint FK_Fact_Condition   Foreign Key (ConditionKey)   References dbo.Dim_Condition(ConditionKey),
    Constraint FK_Fact_Year        Foreign Key (YearKey)        References dbo.Dim_Year(YearKey),
    Constraint FK_Fact_Profile     Foreign Key (ProfileKey)     References dbo.Dim_PatientProfile(ProfileKey),

    Constraint CK_Fact_DeathCount Check (DeathCount In (0,1)));

-- Multi-Valued Dimension
Create Table dbo.Fact_PatientCondition(
    FactKey BIGINT NOT NULL,
    ConditionKey INT NOT NULL,
    Constraint PK_Fact_PatientCondition Primary Key (FactKey, ConditionKey),
    Constraint FK_FPC_Fact      Foreign Key (FactKey)      References dbo.Fact_Mortality(FactKey),
    Constraint FK_FPC_Condition Foreign Key (ConditionKey) References dbo.Dim_Condition(ConditionKey));



                        ------------=//Loading the Dimensions//=------------

Insert Into dbo.Dim_Governorate(Governorate_ID, Governorate_Name)
Select Governorate_ID, Governorate_Name From dbo.Governorates;

Insert Into dbo.Dim_AgeGroup(Age_Group_ID, Age_Group_Name, Min_Age, Max_Age)
Select Age_Group_ID, Age_Group_Name, Min_Age, Max_Age From dbo.Age_Groups;

Insert Into dbo.Dim_Education(Education_Level_ID, Education_Level_Name)
Select Education_Level_ID, Education_Level_Name From dbo.Education_Levels;

Insert Into dbo.Dim_Insurance(Insurance_ID, Insurance_Name)
Select Insurance_ID, Insurance_Name From dbo.Insurance_Types;

Insert Into dbo.Dim_Access(Access_ID, Access_Name)
Select Access_ID, Access_Name From dbo.Healthcare_Access;

Insert Into dbo.Dim_Condition(Condition_ID, Condition_Name)
Select Condition_ID, Condition_Name From dbo.Conditions;

Insert Into dbo.Dim_Year(YearKey, Baseline_Year)
Select Distinct Baseline_Year, Baseline_Year From dbo.Patients;

Insert Into dbo.Dim_PatientProfile(Sex, Residence, Income_Quintile, Current_Smoker, Physical_Inactivity, Obesity)
Select Distinct Sex, Residence, Income_Quintile, Current_Smoker, Physical_Inactivity, Obesity
From dbo.Patients;


                          ------------=//Loading the Fact//=------------

Insert Into dbo.Fact_Mortality(
        Record_ID, GovernorateKey, AgeGroupKey, EducationKey, InsuranceKey,
        AccessKey, ConditionKey, YearKey, ProfileKey,
        DeathCount, Age, BMI, Distance_To_Healthcare_KM, Healthcare_Visits_Year)

Select p.Record_ID,
       dg.GovernorateKey, da.AgeGroupKey, de.EducationKey, di.InsuranceKey,
       dac.AccessKey, dc.ConditionKey, dy.YearKey, dp.ProfileKey,
       Cast(p.Died_Within_12_Months As Int), p.Age, p.BMI, p.Distance_To_Healthcare_KM, p.Healthcare_Visits_Year

From dbo.Patients p
Join dbo.Dim_Governorate dg  On dg.Governorate_ID      = p.Governorate_ID
Join dbo.Dim_AgeGroup    da  On da.Age_Group_ID        = p.Age_Group_ID
Join dbo.Dim_Education   de  On de.Education_Level_ID  = p.Education_Level_ID
Join dbo.Dim_Insurance   di  On di.Insurance_ID        = p.Insurance_ID
Join dbo.Dim_Access      dac On dac.Access_ID          = p.Access_ID
Join dbo.Dim_Condition   dc  On dc.Condition_ID        = p.Main_Condition_ID
Join dbo.Dim_Year        dy  On dy.Baseline_Year       = p.Baseline_Year
Join dbo.Dim_PatientProfile dp On dp.Sex = p.Sex And dp.Residence = p.Residence
                              And dp.Income_Quintile = p.Income_Quintile
                              And dp.Current_Smoker = p.Current_Smoker
                              And dp.Physical_Inactivity = p.Physical_Inactivity
                              And dp.Obesity = p.Obesity;

Select Count(*) As FactRows From dbo.Fact_Mortality;

Insert Into dbo.Fact_PatientCondition(FactKey, ConditionKey)
Select f.FactKey, dc.ConditionKey
From dbo.Fact_Mortality f
Join dbo.Patient_Conditions pc On pc.Record_ID = f.Record_ID
Join dbo.Dim_Condition dc      On dc.Condition_ID = pc.Condition_ID;

Select Count(*) As FactConditionRows From dbo.Fact_PatientCondition;


                     ------------=//Star Schema Queries//=------------

-- 1) vw_Governorate_Mortality
Select g.Governorate_Name,
       Count(*) As TotalPatients,
       Sum(f.DeathCount) As TotalDeaths,
       Cast(Round(Sum(f.DeathCount) * 100.0 / Count(*), 2) As Decimal(5,2)) As DeathRatePercent
From dbo.Fact_Mortality f
Join dbo.Dim_Governorate g On g.GovernorateKey = f.GovernorateKey
Group By g.Governorate_Name
Order By DeathRatePercent Desc;

-- 2) Age_Groups × Insurance_Types

Select a.Age_Group_Name, i.Insurance_Name,
       Count(*) As TotalPatients,
       Sum(f.DeathCount) As TotalDeaths,
       Cast(Round(Sum(f.DeathCount) * 100.0 / Count(*), 2) As Decimal(5,2)) As DeathRatePercent
From dbo.Fact_Mortality f
Join dbo.Dim_AgeGroup a  On a.AgeGroupKey  = f.AgeGroupKey
Join dbo.Dim_Insurance i On i.InsuranceKey = f.InsuranceKey
Group By a.Age_Group_Name, a.Min_Age, i.Insurance_Name
Order By a.Min_Age, DeathRatePercent Desc;

-- 3) Multi Disease
Select c.Condition_Name,
       Count(*) As TotalCases,
       Sum(f.DeathCount) As TotalDeaths
From dbo.Fact_PatientCondition pc
Join dbo.Dim_Condition c On c.ConditionKey = pc.ConditionKey
Join dbo.Fact_Mortality f On f.FactKey = pc.FactKey
Group By c.Condition_Name
Order By TotalCases Desc;