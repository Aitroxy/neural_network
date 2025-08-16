# Neural Network

Neural Network is a project dedicated to exploring and implementing neural networks on a chess game.
The main goal of this project is to know the state of the board. 
- ## **Check mate**
- ### **Not Check mate**

# Table of Contents
- ## Usage
- ## How Neural Network works
- ## Dataset (File given)
- ## Algorithm

# Usage

Here is the full command line 

```bash
  ./my_torch [--new IN_LAYER [HIDDEN_LAYERS...] OUT_LAYER | --load LOADFILE] [--train | --predict] [--save SAVEFILE] FILE

```

| Argument                                          | Description                                                    | Parameters                                                   |
|----------------------------------------------------|----------------------------------------------------------------|--------------------------------------------------------------|
| `--new IN_LAYER [HIDDEN_LAYERS...] OUT_LAYER`      | Create a new neural network model with specified layers.       | `IN_LAYER`: Number of Input layer size<br>`HIDDEN_LAYERS...`: Number of hidden layers (can be multiple)<br>`OUT_LAYER`: Number Output layer |
| `--load LOADFILE`                                 | Load a pre-existing neural network model from a file.         | `LOADFILE`: Path to the file containing the saved model      |
| `--train` `FILE`                                          | Train the neural network model.                                | `FILE` Path to the input file                                                         |
| `--predict` `FILE`                                     | Make predictions using the trained neural network model.       | `FILE` Path to the input file                                                         |
| `--save SAVEFILE`                                  | Save the trained neural network model to a file.               | `SAVEFILE`: Path to save the trained model                     |
| `--alpha VALUE`                                  | Change the alpha (learning rate)               | `VALUE`: Value between 0 and 1                     |
| `--visualize-trainingc` `FILE`                                  | Visualize with a graphical environnement the training process               | `FILE` Path to the input file                    |




# How Neural Network Works
A neural network is a computational model inspired by the structure and functioning of the human brain. It is a fundamental component of machine learning and artificial intelligence. Comprising interconnected nodes, or artificial neurons, arranged in layers, a neural network processes information and learns patterns from data.

Here's a brief overview of how a neural network works:

 - ### Input Layer:
   The network begins with an input layer that receives raw data. Each node in this layer represents a feature of the input.

  - ### Hidden Layers:
    Intermediate layers, called hidden layers, process the input data through a series of weighted connections. Each connection has an associated weight and each nodes a bias that the network adjusts during training to optimize performance.

  - ### Activation Function:
    Each node in a layer applies an activation function to the weighted sum of its inputs. This introduces non-linearity, allowing the network to capture complex patterns.


  - ### Output Layer:
    The final hidden layer connects to the output layer, producing the network's predictions or classifications. The output layer's nodes represent the desired output or class labels.

  - ### Training:
    During the training phase, the network adjusts its weights based on the error between its predictions and the actual outcomes. This process, known as backpropagation, minimizes the difference between predicted and target values.

  - ### Loss Function:
    A loss function measures the difference between predictions and true values. The goal is to minimize this loss through iterative adjustments to the network's weights.

  - ### Optimization:
    Optimization algorithms, like gradient descent, are used to update the weights systematically, improving the model's accuracy over time.

  - ### Prediction:
    Once trained, the neural network can make predictions or classifications on new, unseen data by passing it through the learned connections and activation functions.

Neural networks excel at tasks such as image recognition, natural language processing, and pattern recognition, making them a cornerstone of modern machine learning applications.

### **Our activation function is sigmoid define like this : σ(γ)=1/(1 + e^−γ)**
### **__Usually neural network are using matrix but we chose to use graphs because it requires less math, and it's a better approch in an algorithmic way, it also simplifies visualization of the program running__**
<br>
Furthermore, this approach is more close to actual shown example, than matrixes which are indeed much faster but harder to use and requires a good understanding of matrix calculus and various formulas.

# Dataset (File given)

Here is my one board of my file

RES: 1-0
CHECKMATE: True
FEN: 8/8/6p1/4RkP1/r4P2/6K1/8/8 b - - 11 60<br>
. . . . . . . .<br>
. . . . . . . .<br>
. . . . . . p .<br>
. . . . R k P .<br>
r . . . . P . .<br>
. . . . . . K .<br>
. . . . . . . .<br>
. . . . . . . .<br>

FEN (Forsyth-Edwards Notation) is a standard notation for describing a particular board position in a chess game,
providing a concise and human-readable representation of the placement of chess pieces on the board.

| Field      | description    |
|------------|-----------|
| RES        | Result of the game, where "1-0" indicates a win for white. | where "0-1" indicates a win for black. | where "1/2-1/2" indicates an equality. |
| CHECKMATE  | Boolean value indicating whether the game ended in checkmate (True) or not (False)   |
| FEN        |  Forsyth-Edwards Notation is a standard notation for describing a particular board position of a chess game |
| Last Field     |  A visual representation of the chessboard using periods (.) for empty squares, letters for pieces (k for black king, R for white rook, etc.), and spaces for separation. | 




# Algorithm

## Forward Propagation

Forward propagation is the initial phase in training a neural network, where input data is processed layer by layer to generate predictions. Neurons in each layer apply weights and activation functions to produce an output that becomes the input for the next layer.

![](https://github.com/EpitechPromo2026/B-CNA-500-RUN-5-1-neuralnetwork-guillyann.ferrere/blob/main/ForwardPropagation.gif)

## Gradient Descent

Gradient descent is an optimization algorithm used to minimize the error or loss function in the training of a neural network. It iteratively adjusts the weights of the network by moving in the direction of steepest descent in the parameter space.

![](https://github.com/EpitechPromo2026/B-CNA-500-RUN-5-1-neuralnetwork-guillyann.ferrere/blob/main/GradientDescent.gif)

### **For this algorithm we are using the primitive of our activation function (sigmoid)**

## Back Propagation

Back propagation is a supervised learning algorithm used to train neural networks by minimizing the error between predicted and actual output. It involves calculating the gradient of the loss function with respect to the weights and updating the weights in the opposite direction of the gradient.

![](https://github.com/EpitechPromo2026/B-CNA-500-RUN-5-1-neuralnetwork-guillyann.ferrere/blob/main/backPropagation.gif)
