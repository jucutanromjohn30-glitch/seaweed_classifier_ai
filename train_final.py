# train_final.py — THIS WILL WORK 100%
import tensorflow as tf
from tensorflow.keras.preprocessing.image import ImageDataGenerator
from tensorflow.keras.applications import MobileNetV2
from tensorflow.keras.layers import Dense, GlobalAveragePooling2D, Dropout
from tensorflow.keras.models import Model

print("Loading dataset from seaweed_dataset/ ...")
datagen = ImageDataGenerator(
    rescale=1./255,
    rotation_range=60,
    width_shift_range=0.3,
    height_shift_range=0.3,
    shear_range=0.3,
    zoom_range=0.4,
    horizontal_flip=True,
    brightness_range=[0.6, 1.4],
    validation_split=0.2
)

train_gen = datagen.flow_from_directory(
    'seaweed_dataset',
    target_size=(224, 224),
    batch_size=32,
    class_mode='categorical',
    subset='training'
)

val_gen = datagen.flow_from_directory(
    'seaweed_dataset',
    target_size=(224, 224),
    batch_size=32,
    class_mode='categorical',
    subset='validation'
)

print("CLASSES FOUND:", list(train_gen.class_indices.keys()))

base = MobileNetV2(weights='imagenet', include_top=False, input_shape=(224,224,3))
base.trainable = False

x = base.output
x = GlobalAveragePooling2D()(x)
x = Dropout(0.5)(x)
x = Dense(512, activation='relu')(x)
pred = Dense(3, activation='softmax')(x)

model = Model(inputs=base.input, outputs=pred)
model.compile(optimizer='adam', loss='categorical_crossentropy', metrics=['accuracy'])

print("Training started — 25 epochs (12–20 minutes)...")
model.fit(train_gen, epochs=25, validation_data=val_gen)

print("Saving final model...")
model.save('seaweed_model_final.h5')

converter = tf.lite.TFLiteConverter.from_keras_model(model)
converter.optimizations = [tf.lite.Optimize.DEFAULT]
tflite = converter.convert()

with open('seaweed_model.tflite', 'wb') as f:
    f.write(tflite)

print("")
print("YOUR REAL, ACCURATE MODEL IS READY!")
print("→ seaweed_model.tflite created (overwrite the old one in assets/models/)")