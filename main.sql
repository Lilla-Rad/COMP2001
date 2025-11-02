CREATE SCHEMA CW1;
CREATE TABLE CW1.LOCATION (
    locationID INT IDENTITY(1,1) NOT NULL,
    location_name VARCHAR(255) NOT NULL,
    CONSTRAINT PK_locations PRIMARY KEY (locationID)
    );

CREATE TABLE CW1.TRAIL_USERS(
    userID INT IDENTITY(1,1) NOT NULL,
    locationID INT,
    email VARCHAR(120),
    username VARCHAR(255) NOT NULL,
    pass VARCHAR(255) NOT NULL,
    dob date,
    profile_pic VARCHAR(255),
    about_me VARCHAR(600),
    phone_num VARCHAR(15),
    unit_metric BIT DEFAULT 'TRUE', -- false is imperial, true is metric
    time_speed BIT DEFAULT 'TRUE', -- false is pace, true is speed
    language varchar(60) NOT NULL DEFAULT 'English (UK)',
    height decimal(5,2),
    weight decimal(5,2),
    user_role BIT DEFAULT 'FALSE', -- false is normal user, true is
admin
    CONSTRAINT PK_user PRIMARY KEY (userID),
    CONSTRAINT FK_locations FOREIGN KEY (locationID) REFERENCES
CW1.LOCATION(locationID)
);

CREATE TABLE CW1.ACTIVITY(
    activityID int IDENTITY(1,1) NOT NULL,
    activity_name VARCHAR(60) UNIQUE NOT NULL,
    CONSTRAINT PK_activity PRIMARY KEY (activityID)
);

CREATE TABLE CW1.USER_ACTIVITIES(
    userID int,
    activityID int,
    CONSTRAINT FK_user FOREIGN KEY (userID) REFERENCES
CW1.TRAIL_USERS(userID),
    CONSTRAINT FK_activity FOREIGN KEY (activityID) REFERENCES
CW1.ACTIVITY(activityID),
    CONSTRAINT PK_useractivity PRIMARY KEY (userID, activityID)
);

INSERT INTO CW1.LOCATION (location_name)
VALUES ('Plymouth, Devon, England'), 
       ('Liverpool, England'),
       ('Kingston upon Thames, Surrey, England');

INSERT INTO CW1.TRAIL_USERS (username, email, pass)
VALUES ('Grace Hopper', 'grace@plymouth.ac.uk', 'ISAD123!');

INSERT INTO CW1.TRAIL_USERS (username, pass)
VALUES ('Ada Lovelace ', 'insecurePassword');

INSERT INTO CW1.TRAIL_USERS (locationID, username, email, 
pass, dob, profile_pic, about_me, phone_num, unit_metric, time_speed, language, height, weight, user_role)
VALUES (1, 'Tim Berners-Lee', 'tim@plymouth.ac.uk', 
'COMP2001!', ‘1994-04-01’, 'bear.png', 'I love the outdoors', '07731042821', 0, 1, 'English (US)', 173, 80.65, 1);

INSERT INTO CW1.ACTIVITY (activity_name)
VALUES ('Biking'),
       ('Surfing'),
       ('Fishing'),
       ('Camping'),
       ('Horseback riding');

INSERT INTO CW1.USER_ACTIVITIES (userID, activityID)
VALUES (1,1),
       (2,1),
       (3,2),
       (3,3);

CREATE OR ALTER VIEW CW1.User_View AS
SELECT users.username, users.email, users.locationID, users.pass,
 users.user_role, COUNT(useract.activityID) AS actnum
  FROM CW1.TRAIL_USERS AS users
       LEFT JOIN CW1.USER_ACTIVITIES AS useract 
       ON users.userID = useract.userID

       LEFT JOIN CW1.ACTIVITY AS act 
       ON useract.activityID = act.activityID
  GROUP BY users.username, users.email, users.locationID, users.pass,
           users.user_role;


CREATE OR ALTER PROCEDURE CW1.User_Create
    @locationID int = NULL,
    @username VARCHAR(255),
    @email VARCHAR(120) = NULL,
    @pass VARCHAR(255),
    @dob date = NULL,
    @profile_pic VARCHAR(255) = NULL,
    @about_me VARCHAR(600) = NULL,
    @phone_num VARCHAR(15) = NULL,
    @unit_metric BIT = 'TRUE',
    @time_speed BIT = 'TRUE',
    @language varchar(60) = 'English (UK)',
    @height decimal(5,2) = NULL,
    @weight decimal(5,2) = NULL,
    @user_role BIT = 'FALSE'
 AS INSERT INTO CW1.TRAIL_USERS(
    locationID, username, email, pass, dob, profile_pic, about_me,
    phone_num, unit_metric, time_speed, language, height, weight,
    user_role)
 VALUES(
    @locationID, @username, @email, @pass, @dob, @profile_pic,
    @about_me, @phone_num, @unit_metric, @time_speed, @language,
    @height, @weight, @user_role);


CREATE OR ALTER PROCEDURE CW1.User_Read @username VARCHAR(255)
AS
SELECT * FROM CW1.User_View
  WHERE username = @username;

EXEC CW1.User_Read @username = "Ada Lovelace";

CREATE OR ALTER PROCEDURE CW1.User_Update
    @locationID int = NULL,
    @username VARCHAR(255),
    @email VARCHAR(120) = NULL,
    @pass VARCHAR(255) = NULL,
    @dob date = NULL,
    @profile_pic VARCHAR(255) = NULL,
    @about_me VARCHAR(600) = NULL,
    @phone_num VARCHAR(15) = NULL,
    @unit_metric BIT = NULL,
    @time_speed BIT = NULL,
    @language varchar(60) = NULL,
    @height decimal(5,2) = NULL,
    @weight decimal(5,2) = NULL,
    @user_role BIT = NULL
 AS
 UPDATE CW1.TRAIL_USERS SET
     locationID=COALESCE(@locationID, locationID),
     email=COALESCE(@email, email),
     pass=COALESCE(@pass, pass),
     dob=COALESCE(@dob, dob),
     profile_pic=COALESCE(@profile_pic, profile_pic),
     about_me=COALESCE(@about_me, about_me),
     phone_num=COALESCE(@phone_num, phone_num),
     unit_metric=COALESCE(@unit_metric, unit_metric),
     time_speed=COALESCE(@time_speed, time_speed),
     language=COALESCE(@language, language),
     height=COALESCE(@height, height),
     weight=COALESCE(@weight, weight),
     user_role=COALESCE(@user_role, user_role)
  WHERE username = @username;


CREATE OR ALTER PROCEDURE CW1.User_Delete @username VARCHAR(255)
AS
BEGIN
    DECLARE @userID INT;
    SELECT @userID = userID FROM CW1.TRAIL_USERS WHERE username = @username;
    IF @userID IS NULL
    BEGIN
        THROW 60000, 'Invalid user!', 1;
        RETURN;
    END;
    BEGIN TRANSACTION;
        BEGIN TRY
            DELETE FROM CW1.USER_ACTIVITIES WHERE userID = @userID;
            DELETE FROM CW1.TRAIL_USERS WHERE userID = @userID;
            COMMIT TRANSACTION;
        END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;

CREATE TABLE CW1.LOG_USERS(
    userID INT,
    email VARCHAR(120),
    username VARCHAR(255),
    pass VARCHAR(255),
    dob date,
    profile_pic VARCHAR(255),
    about_me VARCHAR(600),
    phone_num VARCHAR(15),
    unit_metric BIT,
    time_speed BIT,
    language varchar(60),
    height decimal(5,2),
    weight decimal(5,2),
    user_role BIT,
    creation_time DATETIME DEFAULT GETDATE()
);


CREATE TRIGGER CW1.User_LogTrigger
     ON CW1.TRAIL_USERS
     AFTER INSERT
     AS
      INSERT INTO CW1.LOG_USERS (userID, email, username, pass, dob,
                                profile_pic, about_me, phone_num,
                                unit_metric, time_speed, language,
                                height, weight, user_role)
      SELECT userID, email, username, pass, dob, profile_pic, about_me,
           phone_num, unit_metric, time_speed, language, height, weight,
           user_role FROM inserted;
