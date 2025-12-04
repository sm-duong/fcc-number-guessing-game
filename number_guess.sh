#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read USERNAME

USER_ID=$($PSQL "Select user_id From users Where username='$USERNAME'")
# If user doesn't exist, add new user into the database
if [[ -z $USER_ID ]]
then
    echo "Welcome, $USERNAME! It looks like this is your first time here."
    INSERT_USER=$($PSQL "Insert Into users(username) Values('$USERNAME')")
    USER_ID=$($PSQL "Select user_id From users Where username='$USERNAME'")
else
    GAMES_PLAYED=$($PSQL "Select Count(*) From games Where user_id=$USER_ID")
    BEST_GAME=$($PSQL "Select Min(number_of_guesses) From games where user_id=$USER_ID")

    echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))

echo "Guess the secret number between 1 and 1000:"
NUMBER_OF_GUESSES=0

while true; do
    read GUESS

    if ! [[ $GUESS =~ ^[0-9]+$ ]]
    then
        echo "That is not an integer, guess again:"
        continue
    fi

    (( NUMBER_OF_GUESSES++ ))

    if (( GUESS == SECRET_NUMBER ))
    then
        break
    elif (( GUESS > SECRET_NUMBER ))
    then
        echo "It's lower than that, guess again:"
    else
        echo "It's higher than that, guess again:"
    fi
done

# Insert game result
INSERT_GAME=$($PSQL "Insert Into games(user_id, number_of_guesses, secret_number) Values($USER_ID, $NUMBER_OF_GUESSES, $SECRET_NUMBER)")
echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"
